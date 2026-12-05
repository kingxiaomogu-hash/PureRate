import SwiftUI

struct WatchlistView: View {
    @ObservedObject var viewModel: ConverterViewModel
    let onManageWatchlist: () -> Void
    @StateObject private var hoveredBox = UIBox<String?>(nil)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("多币种同步换算")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(PureTheme.inkPrimary)

                Text("\(viewModel.watchlistCurrencies.count) 种")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(PureTheme.inkTertiary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(PureTheme.surfaceWell)
                    .clipShape(Capsule())

                Spacer()

                Button(action: onManageWatchlist) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 10.5, weight: .semibold))
                        Text("管理币种")
                            .font(.system(size: 11.5, weight: .medium))
                    }
                    .foregroundStyle(PureTheme.accent)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(PureTheme.accentSoft)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(Array(viewModel.watchlistCurrencies.enumerated()), id: \.element.id) { idx, currency in
                    let isSelected = currency.code == viewModel.targetCode
                    let isHovered = hoveredBox.value == currency.code

                    HStack(spacing: 12) {
                        Text(currency.flag)
                            .font(.system(size: 20))
                            .frame(width: 32, height: 32)
                            .background(PureTheme.surfaceWell)
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 5) {
                                Text(currency.code)
                                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                                    .foregroundStyle(PureTheme.inkPrimary)

                                Text(currency.nameCN)
                                    .font(.system(size: 12))
                                    .foregroundStyle(PureTheme.inkSecondary)

                                if isSelected {
                                    Text("当前目标")
                                        .font(.system(size: 9.5, weight: .medium))
                                        .foregroundStyle(PureTheme.accent)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 1.5)
                                        .background(PureTheme.accentSoft)
                                        .clipShape(Capsule())
                                }
                            }

                            Text(viewModel.unitRateString(for: currency))
                                .font(.system(size: 10.5))
                                .foregroundStyle(PureTheme.inkTertiary)
                                .monospacedDigit()
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            VStack(alignment: .trailing, spacing: 1) {
                                Text("\(currency.symbol) \(viewModel.convertedString(for: currency))")
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(PureTheme.inkPrimary)
                            }

                            Button {
                                viewModel.copyConvertedValue(for: currency)
                            } label: {
                                Image(systemName: "doc.on.doc")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(isHovered ? PureTheme.accent : PureTheme.inkTertiary)
                                    .frame(width: 26, height: 26)
                                    .background(isHovered ? PureTheme.accentSoft : PureTheme.surfaceWell)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .help("复制 \(currency.code) 金额")
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        isHovered ? PureTheme.surfaceWell.opacity(0.85) : PureTheme.pureWhite
                    )
                    .contentShape(Rectangle())
                    .onHover { inside in
                        hoveredBox.value = inside ? currency.code : (hoveredBox.value == currency.code ? nil : hoveredBox.value)
                    }
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            viewModel.selectWatchlistCurrency(currency.code)
                        }
                    }

                    if idx < viewModel.watchlistCurrencies.count - 1 {
                        Divider()
                            .overlay(PureTheme.hairline)
                            .padding(.leading, 58)
                    }
                }
            }
            .pureCard(cornerRadius: 18)
        }
    }
}
