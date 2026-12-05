import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: ConverterViewModel
    @StateObject private var pickerModeBox = UIBox<CurrencyPickerMode?>(nil)

    var body: some View {
        ZStack(alignment: .bottom) {
            PureTheme.canvas
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    HeaderBarView(viewModel: viewModel)

                    if let errorMessage = viewModel.errorMessage {
                        errorBanner(message: errorMessage)
                    }

                    ConverterCardView(
                        viewModel: viewModel,
                        onPickSource: { pickerModeBox.value = .source },
                        onPickTarget: { pickerModeBox.value = .target }
                    )

                    TrendSparklineView(
                        trend: viewModel.trend,
                        isLoading: viewModel.isLoadingTrend,
                        fromCode: viewModel.sourceCode,
                        toCode: viewModel.targetCode
                    )

                    WatchlistView(
                        viewModel: viewModel,
                        onManageWatchlist: { pickerModeBox.value = .watchlist }
                    )

                    footerNote
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 22)
            }

            // Copy confirmation floating pill
            if let badge = viewModel.copiedBadgeText {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(PureTheme.liveGreen)
                    Text(badge)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(PureTheme.inkPrimary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(PureTheme.pureWhite)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(PureTheme.hairline, lineWidth: 1))
                .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 4)
                .padding(.bottom, 16)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .frame(minWidth: 420, idealWidth: 468, maxWidth: 640, minHeight: 640, idealHeight: 740, maxHeight: 920)
        .preferredColorScheme(.light)
        .sheet(item: $pickerModeBox.value) { mode in
            CurrencyPickerSheet(mode: mode, viewModel: viewModel)
        }
        .onAppear {
            viewModel.start()
        }
        .onDisappear {
            viewModel.stop()
        }
    }

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.orange)

            Text(message)
                .font(.system(size: 11.5))
                .foregroundStyle(PureTheme.inkPrimary)
                .lineLimit(2)

            Spacer()

            Button("重试") {
                Task { await viewModel.refreshRates() }
            }
            .buttonStyle(.plain)
            .font(.system(size: 11.5, weight: .semibold))
            .foregroundStyle(PureTheme.accent)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(PureTheme.accentSoft)
            .clipShape(Capsule())
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(PureTheme.pureWhite)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.orange.opacity(0.28), lineWidth: 1)
        )
    }

    private var footerNote: some View {
        HStack {
            Text(viewModel.snapshot.map { "国际参考汇率 · 数据源：\($0.providerName)" } ?? "国际参考汇率 · 支持四则运算输入（如 100+25）")
                .font(.system(size: 10.5))
                .foregroundStyle(PureTheme.inkTertiary)
            Spacer()
            Text("每分钟自动更新")
                .font(.system(size: 10.5))
                .foregroundStyle(PureTheme.inkTertiary)
        }
        .padding(.horizontal, 4)
        .padding(.top, 2)
    }
}
