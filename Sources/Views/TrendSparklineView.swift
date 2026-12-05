import SwiftUI

struct TrendSparklineView: View {
    let trend: TrendSeries?
    let isLoading: Bool
    let fromCode: String
    let toCode: String

    var body: some View {
        if let trend, trend.points.count >= 2 {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    HStack(spacing: 6) {
                        Image(systemName: "chart.xyaxis.line")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(PureTheme.accent)
                        Text("近 14 日汇率走势 · \(fromCode)/\(toCode)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(PureTheme.inkPrimary)
                    }

                    Spacer()

                    if let change = trend.changePercent {
                        let isUp = change >= 0
                        Text(String(format: "%@%.2f%%", isUp ? "+" : "", change))
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(isUp ? PureTheme.liveGreen : PureTheme.negativeRed)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background((isUp ? PureTheme.liveGreen : PureTheme.negativeRed).opacity(0.1))
                            .clipShape(Capsule())
                    }
                }

                SparklineCanvas(points: trend.points)
                    .frame(height: 54)

                HStack {
                    Text("低点 \(RateCalculator.formatUnitRate(trend.minRate))")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(PureTheme.inkTertiary)
                        .monospacedDigit()

                    Spacer()

                    if let first = trend.points.first?.dateString, let last = trend.points.last?.dateString {
                        Text("\(shortDate(first)) — \(shortDate(last))")
                            .font(.system(size: 10.5, weight: .regular))
                            .foregroundStyle(PureTheme.inkTertiary)
                            .monospacedDigit()
                    }

                    Spacer()

                    Text("高点 \(RateCalculator.formatUnitRate(trend.maxRate))")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(PureTheme.inkTertiary)
                        .monospacedDigit()
                }
            }
            .padding(14)
            .pureCard(cornerRadius: 16)
        } else if isLoading {
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                Text("正在加载 \(fromCode)/\(toCode) 近期走势...")
                    .font(.system(size: 11.5))
                    .foregroundStyle(PureTheme.inkTertiary)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .pureCard(cornerRadius: 14)
        }
    }

    private func shortDate(_ iso: String) -> String {
        let parts = iso.split(separator: "-")
        guard parts.count == 3 else { return iso }
        return "\(parts[1])/\(parts[2])"
    }
}

private struct SparklineCanvas: View {
    let points: [TrendPoint]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let minVal = points.map(\.rate).min() ?? 0
            let maxVal = points.map(\.rate).max() ?? 1
            let span = max(maxVal - minVal, 1e-9)

            let coords: [CGPoint] = points.enumerated().map { idx, pt in
                let x = points.count > 1 ? w * CGFloat(idx) / CGFloat(points.count - 1) : w / 2
                let normalized = (pt.rate - minVal) / span
                let y = h - 6 - CGFloat(normalized) * (h - 12)
                return CGPoint(x: x, y: y)
            }

            ZStack {
                // Soft vertical gradient fill
                Path { path in
                    guard let first = coords.first, let last = coords.last else { return }
                    path.move(to: CGPoint(x: first.x, y: h))
                    path.addLine(to: first)
                    for pt in coords.dropFirst() {
                        path.addLine(to: pt)
                    }
                    path.addLine(to: CGPoint(x: last.x, y: h))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [PureTheme.accent.opacity(0.14), PureTheme.accent.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                // Crisp trend stroke
                Path { path in
                    guard let first = coords.first else { return }
                    path.move(to: first)
                    for pt in coords.dropFirst() {
                        path.addLine(to: pt)
                    }
                }
                .stroke(
                    PureTheme.accent,
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                )

                // End point highlight dot
                if let last = coords.last {
                    Circle()
                        .fill(PureTheme.pureWhite)
                        .frame(width: 8, height: 8)
                        .overlay(Circle().stroke(PureTheme.accent, lineWidth: 2))
                        .position(last)
                }
            }
        }
    }
}
