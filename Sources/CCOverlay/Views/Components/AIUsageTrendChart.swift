import SwiftUI

struct AIUsageHistorySeries: Identifiable {
    let provider: CLIProvider
    let points: [UsageHistoryPoint]

    var id: CLIProvider { provider }

    var tint: Color {
        switch provider {
        case .codex: .brandAccent
        case .claudeCode: .orange
        }
    }
}

/// Shared 48-point, seven-day headroom chart for the dashboard and overlay.
struct AIUsageTrendChart: View {
    let series: [AIUsageHistorySeries]

    private var hasEnoughHistory: Bool {
        series.contains { $0.points.count >= 2 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Label(AppLocalization.text("7-day AI headroom"), systemImage: "chart.xyaxis.line")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                legend
            }

            if hasEnoughHistory {
                trendPlot
                    .frame(height: 48)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(AppLocalization.text("Seven day AI headroom history"))
                    .accessibilityValue(accessibilitySummary)
            } else {
                Text(AppLocalization.text("Keep CC-Overlay running to build a private local AI trend."))
                    .font(.system(size: 8))
                    .foregroundStyle(.tertiary)
                    .frame(height: 48, alignment: .center)
            }
        }
        .padding(.top, 2)
    }

    private var trendPlot: some View {
        let timestamps = series.flatMap { $0.points.map(\.timestamp) }
        let start = timestamps.min() ?? .distantPast
        let seconds = max(timestamps.max()?.timeIntervalSince(start) ?? 0, 1)

        return GeometryReader { geometry in
            ZStack {
                ForEach(series) { item in
                    Path { path in
                        let points = item.points.sorted { $0.timestamp < $1.timestamp }
                        for (index, point) in points.enumerated() {
                            let x = point.timestamp.timeIntervalSince(start) / seconds * geometry.size.width
                            let headroom = min(max(point.remainingPercentage, 0), 100)
                            let y = (1 - headroom / 100) * geometry.size.height
                            let position = CGPoint(x: x, y: y)
                            if index == 0 { path.move(to: position) }
                            else { path.addLine(to: position) }
                        }
                    }
                    .stroke(item.tint, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                }
            }
        }
        .padding(1)
    }

    @ViewBuilder
    private var legend: some View {
        HStack(spacing: 6) {
            ForEach(series) { item in
                HStack(spacing: 3) {
                    Circle()
                        .fill(item.tint)
                        .frame(width: 5, height: 5)
                    Text(item.provider.rawValue)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var accessibilitySummary: String {
        series.compactMap { item in
            guard let latest = item.points.last else { return nil }
            let remaining = Int(latest.remainingPercentage.rounded()).formatted()
            return AppLocalization.text("%@ %@ percent remaining", item.provider.rawValue, remaining)
        }
        .joined(separator: ", ")
    }
}
