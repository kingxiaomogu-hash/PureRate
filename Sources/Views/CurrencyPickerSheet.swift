import SwiftUI

enum CurrencyPickerMode: Identifiable {
    case source
    case target
    case watchlist

    var id: String {
        switch self {
        case .source: return "source"
        case .target: return "target"
        case .watchlist: return "watchlist"
        }
    }

    var title: String {
        switch self {
        case .source: return "选择持有币种"
        case .target: return "选择目标币种"
        case .watchlist: return "管理多币种列表"
        }
    }
}

struct CurrencyPickerSheet: View {
    let mode: CurrencyPickerMode
    @ObservedObject var viewModel: ConverterViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var searchBox = UIBox("")

    private var filtered: [Currency] {
        CurrencyCatalog.all.filter { $0.matches(query: searchBox.value) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top Bar
            HStack {
                Text(mode.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(PureTheme.inkPrimary)

                Spacer()

                Button("完成") {
                    dismiss()
                }
                .buttonStyle(.plain)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(PureTheme.accent)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(PureTheme.accentSoft)
                .clipShape(Capsule())
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 12)

            // Search Field
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(PureTheme.inkTertiary)

                TextField("搜索代码、中文或英文（如 USD / 美元 / 日元）", text: $searchBox.value)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .foregroundStyle(PureTheme.inkPrimary)

                if !searchBox.value.isEmpty {
                    Button {
                        searchBox.value = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(PureTheme.inkTertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(PureTheme.surfaceWell)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(PureTheme.hairline, lineWidth: 1))
            .padding(.horizontal, 18)
            .padding(.bottom, 12)

            Divider().overlay(PureTheme.hairline)

            // Currency List
            ScrollView {
                LazyVStack(spacing: 2) {
                    ForEach(filtered) { currency in
                        Button {
                            handleSelection(currency)
                        } label: {
                            HStack(spacing: 12) {
                                Text(currency.flag)
                                    .font(.system(size: 20))
                                    .frame(width: 30, height: 30)
                                    .background(PureTheme.surfaceWell)
                                    .clipShape(Circle())

                                VStack(alignment: .leading, spacing: 1) {
                                    HStack(spacing: 6) {
                                        Text(currency.code)
                                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                                            .foregroundStyle(PureTheme.inkPrimary)
                                        Text(currency.symbol)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(PureTheme.inkTertiary)
                                    }
                                    Text(currency.displaySubtitle)
                                        .font(.system(size: 11.5))
                                        .foregroundStyle(PureTheme.inkSecondary)
                                }

                                Spacer()

                                if isSelected(currency) {
                                    Image(systemName: mode.id == "watchlist" ? "checkmark.circle.fill" : "checkmark")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(PureTheme.accent)
                                } else if mode.id == "watchlist" {
                                    Image(systemName: "circle")
                                        .font(.system(size: 15))
                                        .foregroundStyle(PureTheme.inkTertiary.opacity(0.6))
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(isSelected(currency) ? PureTheme.accentSoft.opacity(0.7) : PureTheme.pureWhite)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(12)
            }
        }
        .frame(width: 390, height: 480)
        .background(PureTheme.pureWhite)
        .preferredColorScheme(.light)
    }

    private func isSelected(_ currency: Currency) -> Bool {
        switch mode {
        case .source:
            return currency.code == viewModel.sourceCode
        case .target:
            return currency.code == viewModel.targetCode
        case .watchlist:
            return viewModel.watchlistCodes.contains(currency.code)
        }
    }

    private func handleSelection(_ currency: Currency) {
        switch mode {
        case .source:
            if currency.code == viewModel.targetCode {
                viewModel.swapCurrencies()
            } else {
                viewModel.sourceCode = currency.code
            }
            dismiss()
        case .target:
            if currency.code == viewModel.sourceCode {
                viewModel.swapCurrencies()
            } else {
                viewModel.targetCode = currency.code
            }
            dismiss()
        case .watchlist:
            viewModel.toggleWatchlist(currency.code)
        }
    }
}
