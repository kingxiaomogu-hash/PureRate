import SwiftUI

struct ConverterCardView: View {
    @ObservedObject var viewModel: ConverterViewModel
    let onPickSource: () -> Void
    let onPickTarget: () -> Void

    @StateObject private var swapTurnsBox = UIBox<Double>(0)
    @FocusState private var isAmountFocused: Bool

    private let quickAmounts: [(String, Double)] = [
        ("100", 100),
        ("500", 500),
        ("1,000", 1000),
        ("5,000", 5000),
        ("10,000", 10000)
    ]

    var body: some View {
        VStack(spacing: 14) {
            // Source Currency Well
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("持有金额")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(PureTheme.inkTertiary)
                    Spacer()
                    if viewModel.isExpressionInput {
                        Text("= \(RateCalculator.formatEditable(viewModel.parsedAmount))")
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(PureTheme.accent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(PureTheme.accentSoft)
                            .clipShape(Capsule())
                    }
                }

                HStack(spacing: 12) {
                    currencyButton(currency: viewModel.sourceCurrency, action: onPickSource)

                    Spacer(minLength: 4)

                    HStack(spacing: 4) {
                        Text(viewModel.sourceCurrency.symbol)
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundStyle(PureTheme.inkTertiary)

                        TextField("0", text: $viewModel.amountText)
                            .textFieldStyle(.plain)
                            .multilineTextAlignment(.trailing)
                            .font(.system(size: 28, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(PureTheme.inkPrimary)
                            .focused($isAmountFocused)
                            .frame(minWidth: 90, maxWidth: 210)
                    }
                }
            }
            .padding(14)
            .background(PureTheme.surfaceWell)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isAmountFocused ? PureTheme.accent.opacity(0.45) : PureTheme.hairline, lineWidth: isAmountFocused ? 1.5 : 1)
            )

            // Swap Control & Unit Rate Bar
            HStack(spacing: 10) {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                        swapTurnsBox.value += 180
                        viewModel.swapCurrencies()
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 12, weight: .semibold))
                            .rotationEffect(.degrees(swapTurnsBox.value))
                        Text("互换")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(PureTheme.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(PureTheme.pureWhite)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(PureTheme.accent.opacity(0.22), lineWidth: 1))
                    .shadow(color: PureTheme.shadow, radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .help("交换源币种与目标币种 (⇧⌘S)")

                VStack(alignment: .leading, spacing: 1) {
                    Text(viewModel.formattedUnitRate)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(PureTheme.inkPrimary)
                        .monospacedDigit()
                    if !viewModel.formattedInverseRate.isEmpty {
                        Text(viewModel.formattedInverseRate)
                            .font(.system(size: 10.5, weight: .regular))
                            .foregroundStyle(PureTheme.inkTertiary)
                            .monospacedDigit()
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 2)

            // Target Currency Result Well
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("实时换算结果")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(PureTheme.inkTertiary)

                    Spacer()

                    Button {
                        viewModel.copyPrimaryResult()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 10.5, weight: .medium))
                            Text("复制")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundStyle(PureTheme.inkSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(PureTheme.surfaceWell)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(PureTheme.hairline, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .help("复制换算结果")
                }

                HStack(spacing: 12) {
                    currencyButton(currency: viewModel.targetCurrency, action: onPickTarget)

                    Spacer(minLength: 4)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(viewModel.targetCurrency.symbol)
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundStyle(PureTheme.accent.opacity(0.75))

                        Text(viewModel.formattedConvertedValue)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(PureTheme.inkPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .textSelection(.enabled)
                    }
                }
            }
            .padding(14)
            .background(PureTheme.pureWhite)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(PureTheme.strongHairline, lineWidth: 1)
            )

            // Quick Amount Pills
            HStack(spacing: 6) {
                ForEach(quickAmounts, id: \.0) { label, value in
                    Button {
                        viewModel.setQuickAmount(value)
                    } label: {
                        Text(label)
                            .font(.system(size: 11.5, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(
                                viewModel.parsedAmount == value ? PureTheme.accent : PureTheme.inkSecondary
                            )
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(
                                viewModel.parsedAmount == value ? PureTheme.accentSoft : PureTheme.surfaceWell
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                Button {
                    viewModel.amountText = ""
                    isAmountFocused = true
                } label: {
                    Text("清空")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(PureTheme.inkTertiary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .pureCard(cornerRadius: 20)
    }

    private func currencyButton(currency: Currency, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(currency.flag)
                    .font(.system(size: 22))
                    .frame(width: 30, height: 30)
                    .background(PureTheme.pureWhite)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(PureTheme.hairline, lineWidth: 1))

                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 3) {
                        Text(currency.code)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(PureTheme.inkPrimary)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(PureTheme.inkTertiary)
                    }
                    Text(currency.nameCN)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(PureTheme.inkSecondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(PureTheme.pureWhite)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(PureTheme.hairline, lineWidth: 1)
            )
            .shadow(color: PureTheme.shadow, radius: 3, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
}
