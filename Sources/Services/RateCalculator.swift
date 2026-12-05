import Foundation

enum RateCalculator {
    /// Parses numeric input or basic arithmetic expressions (e.g. "100+50", "1,250.5", "200*3").
    static func parseAmount(_ raw: String) -> Double? {
        let cleaned = raw
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "，", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "×", with: "*")
            .replacingOccurrences(of: "÷", with: "/")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if cleaned.isEmpty { return 0 }
        if let direct = Double(cleaned), direct.isFinite, direct >= 0 {
            return direct
        }

        // Support simple safe + - * / expressions using a tiny recursive descent evaluator.
        guard cleaned.allSatisfy({ $0.isNumber || "+-*/.()".contains($0) }) else {
            return nil
        }

        var parser = SimpleExpressionParser(cleaned)
        guard let value = parser.parse(), value.isFinite else { return nil }
        return max(0, value)
    }

    static func formatConverted(_ value: Double, currency: Currency) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.usesGroupingSeparator = true

        let absVal = abs(value)
        if absVal == 0 {
            formatter.minimumFractionDigits = min(currency.decimalPlaces, 2)
            formatter.maximumFractionDigits = min(currency.decimalPlaces, 2)
        } else if absVal < 0.01 {
            formatter.minimumFractionDigits = 4
            formatter.maximumFractionDigits = 6
        } else if absVal < 1 {
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 4
        } else {
            formatter.minimumFractionDigits = currency.decimalPlaces
            formatter.maximumFractionDigits = max(currency.decimalPlaces, 2)
        }

        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }

    static func formatUnitRate(_ rate: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        if rate >= 100 {
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 3
        } else if rate >= 1 {
            formatter.minimumFractionDigits = 4
            formatter.maximumFractionDigits = 4
        } else {
            formatter.minimumFractionDigits = 4
            formatter.maximumFractionDigits = 6
        }
        return formatter.string(from: NSNumber(value: rate)) ?? String(format: "%.4f", rate)
    }

    static func formatEditable(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", value)
        }
        let formatted = String(format: "%.4f", value)
        var trimmed = formatted
        while trimmed.last == "0" { trimmed.removeLast() }
        if trimmed.last == "." { trimmed.removeLast() }
        return trimmed
    }
}

private struct SimpleExpressionParser {
    private let chars: [Character]
    private var index: Int = 0

    init(_ input: String) {
        self.chars = Array(input)
    }

    mutating func parse() -> Double? {
        guard let result = parseAddSub(), index == chars.count else {
            return nil
        }
        return result
    }

    private mutating func parseAddSub() -> Double? {
        guard var left = parseMulDiv() else { return nil }
        while index < chars.count {
            let op = chars[index]
            if op == "+" || op == "-" {
                index += 1
                guard let right = parseMulDiv() else { return nil }
                left = (op == "+") ? (left + right) : (left - right)
            } else {
                break
            }
        }
        return left
    }

    private mutating func parseMulDiv() -> Double? {
        guard var left = parsePrimary() else { return nil }
        while index < chars.count {
            let op = chars[index]
            if op == "*" || op == "/" {
                index += 1
                guard let right = parsePrimary() else { return nil }
                if op == "/" {
                    if right == 0 { return nil }
                    left /= right
                } else {
                    left *= right
                }
            } else {
                break
            }
        }
        return left
    }

    private mutating func parsePrimary() -> Double? {
        guard index < chars.count else { return nil }

        if chars[index] == "+" {
            index += 1
            return parsePrimary()
        }
        if chars[index] == "-" {
            index += 1
            guard let v = parsePrimary() else { return nil }
            return -v
        }

        if chars[index] == "(" {
            index += 1
            guard let inner = parseAddSub(), index < chars.count, chars[index] == ")" else {
                return nil
            }
            index += 1
            return inner
        }

        let start = index
        var hasDot = false
        while index < chars.count {
            let ch = chars[index]
            if ch.isNumber {
                index += 1
            } else if ch == "." && !hasDot {
                hasDot = true
                index += 1
            } else {
                break
            }
        }

        guard index > start else { return nil }
        return Double(String(chars[start..<index]))
    }
}
