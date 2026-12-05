import Foundation

final class ExchangeRateService: Sendable {
    private let session: URLSession
    private let cacheKey = "PureRate.CachedSnapshot.v1"

    init(session: URLSession? = nil) {
        if let session {
            self.session = session
        } else {
            let config = URLSessionConfiguration.ephemeral
            config.timeoutIntervalForRequest = 8
            config.timeoutIntervalForResource = 12
            config.requestCachePolicy = .reloadIgnoringLocalCacheData
            config.httpAdditionalHeaders = [
                "Accept": "application/json",
                "User-Agent": "PureRate/1.0 (macOS)"
            ]
            self.session = URLSession(configuration: config)
        }
    }

    // MARK: - Cache

    func loadCachedSnapshot() -> RateSnapshot? {
        guard let data = UserDefaults.standard.data(forKey: cacheKey) else { return nil }
        return try? JSONDecoder().decode(RateSnapshot.self, from: data)
    }

    func saveCachedSnapshot(_ snapshot: RateSnapshot) {
        if let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: cacheKey)
        }
    }

    // MARK: - Live Multi-Provider Fetch

    func fetchLiveRates(base: String = "USD") async throws -> RateSnapshot {
        let baseCode = base.uppercased()
        var errors: [String] = []

        // Provider 1: ExchangeRate-API Open Access (global, 160+ currencies, real-time international rates)
        do {
            let snapshot = try await fetchFromOpenERAPI(base: baseCode)
            saveCachedSnapshot(snapshot)
            return snapshot
        } catch {
            errors.append("ER-API: \(error.localizedDescription)")
        }

        // Provider 2: FawazAhmed0 Currency API on jsDelivr CDN (fast worldwide including mainland China)
        do {
            let snapshot = try await fetchFromJsDelivr(base: baseCode)
            saveCachedSnapshot(snapshot)
            return snapshot
        } catch {
            errors.append("jsDelivr: \(error.localizedDescription)")
        }

        // Provider 3: Frankfurter / ECB Reference Rates
        do {
            let snapshot = try await fetchFromFrankfurter(base: baseCode)
            saveCachedSnapshot(snapshot)
            return snapshot
        } catch {
            errors.append("ECB: \(error.localizedDescription)")
        }

        throw RateFetchError.allProvidersFailed(errors.joined(separator: "; "))
    }

    // MARK: - Historical Trend (7D / 30D)

    func fetchTrend(from sourceCode: String, to targetCode: String, days: Int = 14) async -> TrendSeries? {
        let src = sourceCode.uppercased()
        let dst = targetCode.uppercased()
        guard src != dst else { return nil }

        let calendar = Calendar(identifier: .gregorian)
        let today = Date()
        guard let startDate = calendar.date(byAdding: .day, value: -days, to: today) else { return nil }

        let df = DateFormatter()
        df.calendar = calendar
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "yyyy-MM-dd"

        let startStr = df.string(from: startDate)
        let endStr = df.string(from: today)

        guard let url = URL(string: "https://api.frankfurter.dev/v1/\(startStr)..\(endStr)?base=\(src)&symbols=\(dst)") else {
            return nil
        }

        do {
            let (data, response) = try await session.data(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return nil
            }
            return try Self.parseFrankfurterTrend(data: data, from: src, to: dst)
        } catch {
            return nil
        }
    }

    // MARK: - Provider Implementations

    private func fetchFromOpenERAPI(base: String) async throws -> RateSnapshot {
        guard let url = URL(string: "https://open.er-api.com/v6/latest/\(base)") else {
            throw RateFetchError.invalidResponse
        }
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw RateFetchError.invalidResponse
        }
        return try Self.parseOpenERAPI(data: data)
    }

    private func fetchFromJsDelivr(base: String) async throws -> RateSnapshot {
        let lower = base.lowercased()
        guard let url = URL(string: "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/\(lower).json") else {
            throw RateFetchError.invalidResponse
        }
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw RateFetchError.invalidResponse
        }
        return try Self.parseJsDelivr(data: data, base: base)
    }

    private func fetchFromFrankfurter(base: String) async throws -> RateSnapshot {
        guard let url = URL(string: "https://api.frankfurter.dev/v1/latest?base=\(base)") else {
            throw RateFetchError.invalidResponse
        }
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw RateFetchError.invalidResponse
        }
        return try Self.parseFrankfurter(data: data)
    }

    // MARK: - Pure Parsers (also unit-tested)

    static func parseOpenERAPI(data: Data) throws -> RateSnapshot {
        struct OpenERResponse: Decodable {
            let result: String?
            let base_code: String
            let rates: [String: Double]
            let time_last_update_unix: TimeInterval?
        }

        let decoded = try JSONDecoder().decode(OpenERResponse.self, from: data)
        if let result = decoded.result, result.lowercased() != "success" {
            throw RateFetchError.invalidResponse
        }
        guard !decoded.rates.isEmpty else {
            throw RateFetchError.invalidResponse
        }
        var upperRates: [String: Double] = [:]
        for (k, v) in decoded.rates {
            upperRates[k.uppercased()] = v
        }
        upperRates[decoded.base_code.uppercased()] = 1.0

        return RateSnapshot(
            baseCode: decoded.base_code.uppercased(),
            rates: upperRates,
            updatedAt: Date(),
            providerName: "ExchangeRate International"
        )
    }

    static func parseJsDelivr(data: Data, base: String) throws -> RateSnapshot {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let map = root[base.lowercased()] as? [String: Any] else {
            throw RateFetchError.invalidResponse
        }

        var rates: [String: Double] = [:]
        for (k, v) in map {
            if let num = v as? Double {
                rates[k.uppercased()] = num
            } else if let num = v as? NSNumber {
                rates[k.uppercased()] = num.doubleValue
            }
        }
        guard !rates.isEmpty else {
            throw RateFetchError.invalidResponse
        }
        rates[base.uppercased()] = 1.0

        return RateSnapshot(
            baseCode: base.uppercased(),
            rates: rates,
            updatedAt: Date(),
            providerName: "Global FX CDN"
        )
    }

    static func parseFrankfurter(data: Data) throws -> RateSnapshot {
        struct FrankfurterResponse: Decodable {
            let base: String
            let rates: [String: Double]
        }

        let decoded = try JSONDecoder().decode(FrankfurterResponse.self, from: data)
        guard !decoded.rates.isEmpty else {
            throw RateFetchError.invalidResponse
        }
        var rates: [String: Double] = [:]
        for (k, v) in decoded.rates {
            rates[k.uppercased()] = v
        }
        rates[decoded.base.uppercased()] = 1.0

        return RateSnapshot(
            baseCode: decoded.base.uppercased(),
            rates: rates,
            updatedAt: Date(),
            providerName: "ECB Reference"
        )
    }

    static func parseFrankfurterTrend(data: Data, from: String, to: String) throws -> TrendSeries? {
        struct TrendResponse: Decodable {
            let rates: [String: [String: Double]]
        }

        let decoded = try JSONDecoder().decode(TrendResponse.self, from: data)
        let points: [TrendPoint] = decoded.rates.keys.sorted().compactMap { dateStr in
            guard let val = decoded.rates[dateStr]?[to] else { return nil }
            return TrendPoint(dateString: dateStr, rate: val)
        }
        guard points.count >= 2 else { return nil }
        return TrendSeries(fromCode: from, toCode: to, points: points)
    }
}
