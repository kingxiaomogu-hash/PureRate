import Foundation

func assertEqual<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    if actual != expected {
        fputs("FAIL [\(label)]: expected \(expected), got \(actual)\n", stderr)
        exit(1)
    }
}

func assertApprox(_ actual: Double?, _ expected: Double, tol: Double = 1e-6, _ label: String) {
    guard let actual else {
        fputs("FAIL [\(label)]: got nil, expected \(expected)\n", stderr)
        exit(1)
    }
    if abs(actual - expected) > tol {
        fputs("FAIL [\(label)]: expected \(expected) ± \(tol), got \(actual)\n", stderr)
        exit(1)
    }
}

@main
struct PureRateTestRunner {
    static func main() throws {
        // 1. Test RateCalculator expression and number parsing
        assertApprox(RateCalculator.parseAmount("100"), 100.0, "parse simple int")
        assertApprox(RateCalculator.parseAmount("1,250.75"), 1250.75, "parse comma decimal")
        assertApprox(RateCalculator.parseAmount("100+25*4"), 200.0, "parse operator precedence")
        assertApprox(RateCalculator.parseAmount("(100+25)*4"), 500.0, "parse parentheses")
        assertApprox(RateCalculator.parseAmount("300÷2"), 150.0, "parse unicode division")
        assertApprox(RateCalculator.parseAmount(""), 0.0, "parse empty")

        // 2. Test Open ER-API JSON parser
        let openERJson = """
        {
          "result": "success",
          "base_code": "USD",
          "time_last_update_unix": 1733400000,
          "rates": { "USD": 1, "CNY": 7.25, "JPY": 150.0, "EUR": 0.92 }
        }
        """.data(using: .utf8)!
        let erSnap = try ExchangeRateService.parseOpenERAPI(data: openERJson)
        assertEqual(erSnap.baseCode, "USD", "ER base")
        assertApprox(erSnap.rate(from: "USD", to: "CNY"), 7.25, "USD->CNY")
        assertApprox(erSnap.rate(from: "CNY", to: "JPY"), 150.0 / 7.25, "cross CNY->JPY")
        assertApprox(erSnap.convert(100, from: "USD", to: "CNY"), 725.0, "convert 100 USD->CNY")

        // 3. Test jsDelivr CDN JSON parser
        let jsdJson = """
        {
          "date": "2026-12-05",
          "usd": { "cny": 7.24, "eur": 0.93, "gbp": 0.79 }
        }
        """.data(using: .utf8)!
        let jsdSnap = try ExchangeRateService.parseJsDelivr(data: jsdJson, base: "USD")
        assertApprox(jsdSnap.rate(from: "USD", to: "CNY"), 7.24, "jsDelivr USD->CNY")
        assertApprox(jsdSnap.rate(from: "GBP", to: "EUR"), 0.93 / 0.79, "jsDelivr GBP->EUR")

        // 4. Test Frankfurter / ECB JSON parser & trend parser
        let ecbJson = """
        {
          "amount": 1.0,
          "base": "USD",
          "date": "2026-12-05",
          "rates": { "CNY": 7.26, "EUR": 0.91 }
        }
        """.data(using: .utf8)!
        let ecbSnap = try ExchangeRateService.parseFrankfurter(data: ecbJson)
        assertApprox(ecbSnap.rate(from: "USD", to: "CNY"), 7.26, "ECB USD->CNY")

        let trendJson = """
        {
          "base": "USD",
          "rates": {
            "2026-12-01": { "CNY": 7.20 },
            "2026-12-02": { "CNY": 7.22 },
            "2026-12-03": { "CNY": 7.272 }
          }
        }
        """.data(using: .utf8)!
        let trend = try ExchangeRateService.parseFrankfurterTrend(data: trendJson, from: "USD", to: "CNY")
        assertEqual(trend?.points.count, 3, "trend point count")
        assertApprox(trend?.changePercent, 1.0, tol: 1e-4, "trend +1% change")

        // 5. Test Currency catalog search (Chinese, English, Code)
        let jpy = CurrencyCatalog.currency(for: "JPY")
        assertEqual(jpy.matches(query: "日元"), true, "search CN")
        assertEqual(jpy.matches(query: "yen"), true, "search EN")
        assertEqual(jpy.matches(query: "jpy"), true, "search code")
        assertEqual(RateCalculator.formatConverted(15000.4, currency: jpy), "15,000.4", "format JPY")

        print("ALL PURERATE UNIT TESTS PASSED (14/14 assertions)")
    }
}
