import Foundation

struct RateSnapshot: Codable, Sendable {
    let baseCode: String
    let rates: [String: Double]
    let updatedAt: Date
    let providerName: String

    /// Converts an amount from any currency to any other currency via the snapshot's base currency.
    func rate(from sourceCode: String, to targetCode: String) -> Double? {
        let src = sourceCode.uppercased()
        let dst = targetCode.uppercased()
        if src == dst { return 1.0 }

        let srcRate: Double?
        if src == baseCode.uppercased() {
            srcRate = 1.0
        } else {
            srcRate = rates[src]
        }

        let dstRate: Double?
        if dst == baseCode.uppercased() {
            dstRate = 1.0
        } else {
            dstRate = rates[dst]
        }

        guard let s = srcRate, let d = dstRate, s > 0 else { return nil }
        return d / s
    }

    func convert(_ amount: Double, from sourceCode: String, to targetCode: String) -> Double? {
        guard let r = rate(from: sourceCode, to: targetCode) else { return nil }
        return amount * r
    }
}

struct TrendPoint: Identifiable, Sendable, Hashable {
    var id: String { dateString }
    let dateString: String
    let rate: Double
}

struct TrendSeries: Sendable {
    let fromCode: String
    let toCode: String
    let points: [TrendPoint]

    var minRate: Double { points.map(\.rate).min() ?? 0 }
    var maxRate: Double { points.map(\.rate).max() ?? 0 }

    var changePercent: Double? {
        guard let first = points.first?.rate, let last = points.last?.rate, first > 0 else { return nil }
        return ((last - first) / first) * 100.0
    }
}

enum RateFetchError: LocalizedError {
    case allProvidersFailed(String)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .allProvidersFailed(let details):
            return "实时汇率拉取失败，请检查网络连接（\(details)）"
        case .invalidResponse:
            return "汇率数据解析失败"
        }
    }
}
