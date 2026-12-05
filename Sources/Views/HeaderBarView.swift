import SwiftUI

struct HeaderBarView: View {
    @ObservedObject var viewModel: ConverterViewModel
    @StateObject private var pulseBox = UIBox(false)

    var body: some View {
        HStack(spacing: 12) {
            // Minimalist App Brand Mark
            HStack(spacing: 10) {
                if let appIcon = NSApp.applicationIconImage {
                    Image(nsImage: appIcon)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 36, height: 36)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(PureTheme.pureWhite)
                            .frame(width: 34, height: 34)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(PureTheme.hairline, lineWidth: 1)
                            )
                            .shadow(color: PureTheme.shadow, radius: 6, x: 0, y: 2)

                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(PureTheme.accent)
                    }
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text("PureRate")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(PureTheme.inkPrimary)

                    Text("实时国际汇率换算")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(PureTheme.inkSecondary)
                }
            }

            Spacer()

            // Live Status Pill + Manual Refresh
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(statusDotColor.opacity(0.25))
                            .frame(width: 12, height: 12)
                            .scaleEffect(pulseBox.value ? 1.25 : 0.85)
                            .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulseBox.value)

                        Circle()
                            .fill(statusDotColor)
                            .frame(width: 6, height: 6)
                    }

                    Text(viewModel.lastUpdatedLabel)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(PureTheme.inkSecondary)
                        .monospacedDigit()
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(PureTheme.pureWhite)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(PureTheme.hairline, lineWidth: 1))
                .help(viewModel.snapshot.map { "数据源：\($0.providerName)" } ?? "等待连接国际汇率数据源")

                Button {
                    Task { await viewModel.refreshRates() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(PureTheme.inkPrimary)
                        .frame(width: 30, height: 30)
                        .background(PureTheme.pureWhite)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(PureTheme.hairline, lineWidth: 1))
                        .shadow(color: PureTheme.shadow, radius: 4, x: 0, y: 1)
                        .rotationEffect(.degrees(viewModel.isRefreshing ? 360 : 0))
                        .animation(
                            viewModel.isRefreshing
                                ? .linear(duration: 0.85).repeatForever(autoreverses: false)
                                : .default,
                            value: viewModel.isRefreshing
                        )
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isRefreshing)
                .help("立即刷新实时汇率 (⌘R)")
            }
        }
        .onAppear { pulseBox.value = true }
    }

    private var statusDotColor: Color {
        if viewModel.errorMessage != nil {
            return Color.orange
        }
        return viewModel.snapshot != nil ? PureTheme.liveGreen : PureTheme.inkTertiary
    }
}
