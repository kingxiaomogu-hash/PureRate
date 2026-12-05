import AppKit
import Combine
import Foundation
import SwiftUI

@MainActor
final class ConverterViewModel: ObservableObject {
    @Published var sourceCode: String {
        didSet {
            UserDefaults.standard.set(sourceCode, forKey: Keys.sourceCode)
            scheduleTrendRefresh()
        }
    }

    @Published var targetCode: String {
        didSet {
            UserDefaults.standard.set(targetCode, forKey: Keys.targetCode)
            scheduleTrendRefresh()
        }
    }

    @Published var amountText: String = "100"
    @Published var watchlistCodes: [String] {
        didSet {
            UserDefaults.standard.set(watchlistCodes, forKey: Keys.watchlist)
        }
    }

    @Published private(set) var snapshot: RateSnapshot?
    @Published private(set) var trend: TrendSeries?
    @Published private(set) var isRefreshing: Bool = false
    @Published private(set) var isLoadingTrend: Bool = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var copiedBadgeText: String?

    private let service: ExchangeRateService
    private var autoRefreshTask: Task<Void, Never>?
    private var trendTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?

    private enum Keys {
        static let sourceCode = "PureRate.sourceCode"
        static let targetCode = "PureRate.targetCode"
        static let watchlist = "PureRate.watchlist"
    }

    init(service: ExchangeRateService = ExchangeRateService()) {
        self.service = service
        self.sourceCode = UserDefaults.standard.string(forKey: Keys.sourceCode) ?? "USD"
        self.targetCode = UserDefaults.standard.string(forKey: Keys.targetCode) ?? "CNY"
        self.watchlistCodes = UserDefaults.standard.stringArray(forKey: Keys.watchlist) ?? CurrencyCatalog.defaultWatchlistCodes
        self.snapshot = service.loadCachedSnapshot()
    }

    var sourceCurrency: Currency {
        CurrencyCatalog.currency(for: sourceCode)
    }

    var targetCurrency: Currency {
        CurrencyCatalog.currency(for: targetCode)
    }

    var parsedAmount: Double {
        RateCalculator.parseAmount(amountText) ?? 0
    }

    var isExpressionInput: Bool {
        let trimmed = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.contains("+") || trimmed.contains("-") || trimmed.contains("*") || trimmed.contains("/") || trimmed.contains("×") || trimmed.contains("÷")
    }

    var directRate: Double? {
        snapshot?.rate(from: sourceCode, to: targetCode)
    }

    var inverseRate: Double? {
        snapshot?.rate(from: targetCode, to: sourceCode)
    }

    var convertedValue: Double? {
        snapshot?.convert(parsedAmount, from: sourceCode, to: targetCode)
    }

    var formattedConvertedValue: String {
        guard let value = convertedValue else { return "--" }
        return RateCalculator.formatConverted(value, currency: targetCurrency)
    }

    var formattedUnitRate: String {
        guard let rate = directRate else { return "汇率加载中..." }
        return "1 \(sourceCode) = \(RateCalculator.formatUnitRate(rate)) \(targetCode)"
    }

    var formattedInverseRate: String {
        guard let rate = inverseRate else { return "" }
        return "1 \(targetCode) = \(RateCalculator.formatUnitRate(rate)) \(sourceCode)"
    }

    var lastUpdatedLabel: String {
        guard let updatedAt = snapshot?.updatedAt else {
            return isRefreshing ? "正在获取实时汇率..." : "等待同步"
        }
        let elapsed = Date().timeIntervalSince(updatedAt)
        if elapsed < 45 {
            return "实时 · 刚刚更新"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return "实时 · \(formatter.string(from: updatedAt))"
    }

    var watchlistCurrencies: [Currency] {
        watchlistCodes
            .filter { $0 != sourceCode }
            .map { CurrencyCatalog.currency(for: $0) }
    }

    func start() {
        Task {
            await refreshRates()
        }
        scheduleTrendRefresh()
        startAutoRefreshTimer()
    }

    func stop() {
        autoRefreshTask?.cancel()
        trendTask?.cancel()
    }

    func refreshRates() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        errorMessage = nil

        do {
            let fresh = try await service.fetchLiveRates(base: "USD")
            snapshot = fresh
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }

        isRefreshing = false
    }

    func swapCurrencies() {
        let oldSource = sourceCode
        sourceCode = targetCode
        targetCode = oldSource
    }

    func setQuickAmount(_ value: Double) {
        amountText = RateCalculator.formatEditable(value)
    }

    func selectWatchlistCurrency(_ code: String) {
        if code == sourceCode { return }
        targetCode = code
    }

    func toggleWatchlist(_ code: String) {
        if let idx = watchlistCodes.firstIndex(of: code) {
            if watchlistCodes.count > 2 {
                watchlistCodes.remove(at: idx)
            }
        } else {
            watchlistCodes.append(code)
        }
    }

    func convertedString(for target: Currency) -> String {
        guard let val = snapshot?.convert(parsedAmount, from: sourceCode, to: target.code) else {
            return "--"
        }
        return RateCalculator.formatConverted(val, currency: target)
    }

    func unitRateString(for target: Currency) -> String {
        guard let r = snapshot?.rate(from: sourceCode, to: target.code) else {
            return "--"
        }
        return "1 \(sourceCode) = \(RateCalculator.formatUnitRate(r)) \(target.code)"
    }

    func copyPrimaryResult() {
        guard let val = convertedValue else { return }
        let formatted = RateCalculator.formatConverted(val, currency: targetCurrency)
        copyToPasteboard("\(formatted) \(targetCode)", toast: "已复制 \(targetCurrency.symbol)\(formatted)")
    }

    func copyConvertedValue(for currency: Currency) {
        guard let val = snapshot?.convert(parsedAmount, from: sourceCode, to: currency.code) else { return }
        let formatted = RateCalculator.formatConverted(val, currency: currency)
        copyToPasteboard("\(formatted) \(currency.code)", toast: "已复制 \(currency.symbol)\(formatted)")
    }

    private func copyToPasteboard(_ string: String, toast: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(string, forType: .string)

        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.2)) {
            copiedBadgeText = toast
        }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.2)) {
                copiedBadgeText = nil
            }
        }
    }

    private func scheduleTrendRefresh() {
        trendTask?.cancel()
        let src = sourceCode
        let dst = targetCode
        trendTask = Task {
            isLoadingTrend = true
            let result = await service.fetchTrend(from: src, to: dst, days: 14)
            guard !Task.isCancelled else { return }
            self.trend = result
            self.isLoadingTrend = false
        }
    }

    private func startAutoRefreshTimer() {
        autoRefreshTask?.cancel()
        autoRefreshTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 60_000_000_000)
                guard !Task.isCancelled else { break }
                await refreshRates()
            }
        }
    }
}
