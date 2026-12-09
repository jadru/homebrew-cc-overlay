import SwiftUI

private enum DashboardMetricDetail: String, Identifiable {
    case cpu
    case ram
    case network
    case ssd
    case power
    case thermal
    case ai

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cpu: "CPU"
        case .ram: "RAM"
        case .network: "Network"
        case .ssd: "SSD"
        case .power: "Power"
        case .thermal: "Thermal"
        case .ai: "AI usage"
        }
    }

    var systemImage: String {
        switch self {
        case .cpu: "cpu"
        case .ram: "memorychip"
        case .network: "arrow.up.arrow.down"
        case .ssd: "internaldrive"
        case .power: "battery.100percent"
        case .thermal: "thermometer.medium"
        case .ai: "wand.and.stars"
        }
    }

    var arrowEdge: Edge {
        switch self {
        case .ram, .power, .thermal:
            .trailing
        default:
            .leading
        }
    }

    var trendTint: Color {
        switch self {
        case .cpu: .mint
        case .ram: .blue
        case .network: .blue
        case .ssd: .indigo
        case .power: .green
        case .thermal: .mint
        case .ai: .brandAccent
        }
    }

    var accessibilityHint: String {
        if self == .ai { return AppLocalization.text("Show AI usage details") }
        return AppLocalization.text("Show %@ details", AppLocalization.text(title).lowercased())
    }
}

/// The on-demand panel is the full system dashboard. The floating overlay
/// deliberately stays compact and opens only metric-specific popovers.
struct SystemCapacityDashboardView: View {
    let systemMetrics: SystemMetricsService
    let multiService: MultiProviderUsageService
    let dockerStorage: DockerStorageService
    let onOpenUsage: () -> Void
    let onRefresh: () -> Void

    @State private var selectedMetricDetail: DashboardMetricDetail?
    @State private var hoveredMetric: DashboardMetricDetail?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var sample: SystemMetricsSample? { systemMetrics.currentSample }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(AppLocalization.text("System metrics"))
                    .font(.system(size: 11, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                systemGrid
            }
            aiSummary
        }
        .onAppear { systemMetrics.setProcessMonitoringEnabled(true) }
        .onDisappear { systemMetrics.setProcessMonitoringEnabled(false) }
    }

    private var systemGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 4), GridItem(.flexible())], spacing: 2) {
            interactiveSystemCard(
                .cpu,
                title: "CPU",
                value: sample?.cpuUsagePercentage.map(NumberFormatting.formatPercentage) ?? "—",
                detail: AppLocalization.text("overall load"),
                icon: "cpu",
                tint: cpuTint
            )
            interactiveSystemCard(
                .ram,
                title: AppLocalization.text("RAM"),
                value: sample?.memory.usagePercentage.map(NumberFormatting.formatPercentage) ?? "—",
                detail: ramDetail,
                icon: "memorychip",
                tint: ramTint
            )
            interactiveSystemCard(
                .network,
                title: AppLocalization.text("Network"),
                value: "↓ \(downloadRate)",
                detail: networkUpload,
                icon: "arrow.up.arrow.down",
                tint: .blue
            )
            interactiveSystemCard(
                .ssd,
                title: AppLocalization.text("SSD free space"),
                value: ssdFreeSpace,
                detail: ssdDetail,
                icon: "internaldrive",
                tint: .indigo
            )
            if let battery = sample?.battery {
                interactiveSystemCard(
                    .power,
                    title: AppLocalization.text("Power"),
                    value: NumberFormatting.formatPercentage(battery.percentage),
                    detail: AppLocalization.text(battery.statusLabel),
                    icon: battery.systemImage,
                    tint: .green
                )
            }
            interactiveSystemCard(
                .thermal,
                title: AppLocalization.text("Thermal"),
                value: sample.map { AppLocalization.text($0.thermalState.label) } ?? "—",
                detail: AppLocalization.text("system temperature"),
                icon: "thermometer.medium",
                tint: thermalTint
            )
        }
        .padding(4)
        .background(Color.primary.opacity(0.025), in: RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.medium)
                .strokeBorder(Color.dividerSubtle)
                .allowsHitTesting(false)
        }
    }

    private func interactiveSystemCard(
        _ metric: DashboardMetricDetail,
        title: String,
        value: String,
        detail: String,
        icon: String,
        tint: Color
    ) -> some View {
        Button {
            selectedMetricDetail = selectedMetricDetail == metric ? nil : metric
        } label: {
            systemCardContent(title, value, detail, icon, tint)
                .background(
                    Color.primary.opacity(hoveredMetric == metric ? 0.07 : 0),
                    in: RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.small)
                )
        }
        .buttonStyle(.plain)
        .onHover { hoveredMetric = $0 ? metric : hoveredMetric == metric ? nil : hoveredMetric }
        .help(metric.accessibilityHint)
        .accessibilityLabel(metric.accessibilityHint)
        .accessibilityValue(value)
        .popover(isPresented: detailBinding(for: metric), arrowEdge: metric.arrowEdge) {
            metricDetailPopover(metric)
        }
    }

    private func systemCardContent(
        _ title: String,
        _ value: String,
        _ detail: String,
        _ icon: String,
        _ tint: Color
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 24, height: 24)
                .background(tint.opacity(0.11), in: RoundedRectangle(cornerRadius: 6))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                Text(detail)
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 8, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var aiSummary: some View {
        Button {
            selectedMetricDetail = selectedMetricDetail == .ai ? nil : .ai
        } label: {
            HStack(spacing: 10) {
                Text(AppLocalization.text("AI usage"))
                    .font(.system(size: 11, weight: .semibold))
                    .fixedSize()
                ForEach(CLIProvider.productOrder) { provider in
                    aiProviderSummary(provider)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Color.primary.opacity(hoveredMetric == .ai ? 0.07 : 0.025),
                in: RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.medium)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.medium)
                    .strokeBorder(Color.dividerSubtle)
                    .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hoveredMetric = $0 ? .ai : hoveredMetric == .ai ? nil : hoveredMetric }
        .help(DashboardMetricDetail.ai.accessibilityHint)
        .accessibilityLabel(DashboardMetricDetail.ai.accessibilityHint)
        .accessibilityValue(aiAccessibilityValue)
        .popover(isPresented: detailBinding(for: .ai), arrowEdge: .bottom) {
            aiUsageDetailPopover
        }
    }

    private func aiProviderSummary(_ provider: CLIProvider) -> some View {
        let value = OverlayUsagePresentation.compactValue(for: multiService.usageData(for: provider))
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 5) {
                ProviderIconView(provider: provider, size: 12)
                Text(provider.rawValue)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 2)
                Text(value?.displayText ?? "—")
                    .font(.system(size: 15, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
            }
            if case let .remainingPercentage(percentage) = value {
                ProgressView(value: Double(percentage), total: 100)
                    .progressViewStyle(.linear)
                    .controlSize(.mini)
                    .tint(Color.usageTint(for: Double(percentage)))
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func detailBinding(for metric: DashboardMetricDetail) -> Binding<Bool> {
        Binding(
            get: { selectedMetricDetail == metric },
            set: { isPresented in
                if !isPresented, selectedMetricDetail == metric { selectedMetricDetail = nil }
            }
        )
    }

    @ViewBuilder
    private func metricDetailPopover(_ metric: DashboardMetricDetail) -> some View {
        switch metric {
        case .cpu:
            systemMetricDetailPopover(metric, sort: .cpu)
        case .ram:
            systemMetricDetailPopover(metric, sort: .memory)
        case .network:
            networkDetailPopover
        case .ssd:
            ssdDetailPopover
        case .power:
            powerDetailPopover
        case .thermal:
            thermalDetailPopover
        case .ai:
            aiUsageDetailPopover
        }
    }

    private func systemMetricDetailPopover(
        _ metric: DashboardMetricDetail,
        sort: SystemProcessSort
    ) -> some View {
        let processes = SystemMetricsService.sortedProcesses(systemMetrics.topProcesses, by: sort)

        return VStack(alignment: .leading, spacing: 12) {
            Label(AppLocalization.text("%@ details", AppLocalization.text(metric.title)), systemImage: metric.systemImage)
                .font(.system(size: 13, weight: .semibold))

            SystemMetricTrendChart(metric: metric, samples: systemMetrics.recentSamples)

            Divider()

            SystemTopProcessesList(processes: processes, sort: sort)
        }
        .padding(12)
        .frame(width: 280, alignment: .leading)
    }

    private var networkDetailPopover: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(AppLocalization.text("Network details"), systemImage: DashboardMetricDetail.network.systemImage)
                .font(.system(size: 13, weight: .semibold))
            DashboardDetailRow(
                label: AppLocalization.text("Download"),
                value: NumberFormatting.formatRate(sample?.network.receivedBytesPerSecond),
                tint: .blue
            )
            DashboardDetailRow(
                label: AppLocalization.text("Upload"),
                value: NumberFormatting.formatRate(sample?.network.sentBytesPerSecond),
                tint: .blue
            )
            Text(AppLocalization.text("Rates use active non-loopback interfaces and update every two seconds."))
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(width: 280, alignment: .leading)
    }

    private var ssdDetailPopover: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(AppLocalization.text("SSD details"), systemImage: DashboardMetricDetail.ssd.systemImage)
                .font(.system(size: 13, weight: .semibold))
            DashboardDetailRow(label: AppLocalization.text("Free space"), value: ssdFreeSpace, tint: .indigo)
            DashboardDetailRow(
                label: AppLocalization.text("Total capacity"),
                value: sample?.storage.totalBytes.map(NumberFormatting.formatBytes) ?? "—"
            )
            Text(AppLocalization.text("Free space on this Mac’s root volume."))
                .font(.system(size: 9))
                .foregroundStyle(.secondary)

            dashboardDockerStorageDetail
        }
        .padding(12)
        .frame(width: 280, alignment: .leading)
        .onAppear { dockerStorage.refreshIfNeeded() }
    }

    @ViewBuilder
    private var dashboardDockerStorageDetail: some View {
        if dockerStorage.isRefreshing && dockerStorage.snapshot == nil {
            Divider()
            HStack(spacing: 6) {
                ProgressView().controlSize(.mini)
                Text(AppLocalization.text("Reading Docker storage…"))
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
        } else if let snapshot = dockerStorage.snapshot {
            Divider()
            VStack(alignment: .leading, spacing: 7) {
                Label(AppLocalization.text("Docker storage"), systemImage: "shippingbox.fill")
                    .font(.system(size: 10, weight: .semibold))

                ForEach(snapshot.categories) { category in
                    DashboardDetailRow(
                        label: category.label,
                        value: NumberFormatting.formatBytes(category.bytes),
                        tint: category.type == "Local Volumes" ? .indigo : .primary
                    )
                }

                if snapshot.volumeCount > 0 {
                    Text(AppLocalization.text("Largest volumes · %@ total", snapshot.volumeCount.formatted()))
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(.secondary)

                    ForEach(snapshot.largestVolumes) { volume in
                        HStack(spacing: 6) {
                            Text(volume.name)
                                .font(.system(size: 9))
                                .lineLimit(1)
                            Spacer()
                            Text(NumberFormatting.formatBytes(volume.bytes))
                                .font(.system(size: 9, weight: .semibold, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    private var powerDetailPopover: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(AppLocalization.text("Power details"), systemImage: DashboardMetricDetail.power.systemImage)
                .font(.system(size: 13, weight: .semibold))
            if let battery = sample?.battery {
                DashboardDetailRow(
                    label: AppLocalization.text("Charge"),
                    value: NumberFormatting.formatPercentage(battery.percentage),
                    tint: .green
                )
                DashboardDetailRow(
                    label: AppLocalization.text("Status"), value: AppLocalization.text(battery.statusLabel), tint: .green
                )
            } else {
                Text(AppLocalization.text("This Mac does not report a battery."))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .frame(width: 280, alignment: .leading)
    }

    private var thermalDetailPopover: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(AppLocalization.text("Thermal details"), systemImage: DashboardMetricDetail.thermal.systemImage)
                .font(.system(size: 13, weight: .semibold))
            DashboardDetailRow(
                label: AppLocalization.text("System state"),
                value: sample.map { AppLocalization.text($0.thermalState.label) } ?? "—",
                tint: thermalTint
            )
            Text(AppLocalization.text("macOS reports system-wide thermal pressure rather than a hardware temperature."))
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(width: 280, alignment: .leading)
    }

    @ViewBuilder
    private var aiUsageDetailPopover: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Spacer()
                Button(AppLocalization.text("Details"), action: onOpenUsage)
                    .controlSize(.mini)
                Button(action: onRefresh) {
                    ZStack {
                        Image(systemName: "arrow.clockwise")
                            .opacity(multiService.isLoading ? 0 : 1)
                        ProgressView()
                            .controlSize(.mini)
                            .opacity(multiService.isLoading ? 1 : 0)
                    }
                    .frame(width: 12, height: 12)
                    .animation(refreshFeedbackAnimation, value: multiService.isLoading)
                }
                .buttonStyle(.borderless)
                .controlSize(.mini)
                .disabled(multiService.isLoading)
                .accessibilityLabel(
                    AppLocalization.text(multiService.isLoading ? "Refreshing provider usage" : "Refresh provider usage")
                )
            }
            AIUsageDetailsView(service: multiService)
        }
        .padding(12)
        .frame(width: 280, alignment: .leading)
    }

    private var refreshFeedbackAnimation: Animation {
        reduceMotion ? DesignTokens.Animation.reducedFeedback : DesignTokens.Animation.popoverContent
    }

    private var aiAccessibilityValue: String {
        CLIProvider.productOrder.map { provider in
            let value = OverlayUsagePresentation.compactValue(for: multiService.usageData(for: provider))
            switch value {
            case let .remainingPercentage(percentage):
                return AppLocalization.text("%@ %@ percent remaining", provider.rawValue, percentage.formatted())
            case let .tokenCount(count):
                return "\(provider.rawValue) \(AppLocalization.text("%@ tokens", count.formatted()))"
            case nil:
                return "\(provider.rawValue) \(AppLocalization.text("Unavailable"))"
            }
        }.joined(separator: ", ")
    }

    private var downloadRate: String {
        NumberFormatting.formatRate(sample?.network.receivedBytesPerSecond)
    }

    private var networkUpload: String {
        "↑ \(NumberFormatting.formatRate(sample?.network.sentBytesPerSecond))"
    }

    private var ramDetail: String {
        guard let memory = sample?.memory else { return AppLocalization.text("reading") }
        let swap = memory.swapUsedBytes.map { AppLocalization.text(" · swap %@", NumberFormatting.formatBytes($0)) } ?? ""
        return AppLocalization.text("pressure %@%@", AppLocalization.text(memory.pressure.label).lowercased(), swap)
    }

    private var ssdFreeSpace: String {
        sample?.storage.availableBytes.map(NumberFormatting.formatBytes) ?? "—"
    }

    private var ssdDetail: String {
        guard let total = sample?.storage.totalBytes else { return AppLocalization.text("root volume free space") }
        return AppLocalization.text("of %@ total", NumberFormatting.formatBytes(total))
    }

    private var cpuTint: Color {
        guard let cpu = sample?.cpuUsagePercentage else { return .secondary }
        return cpu >= 90 ? .red : cpu >= 70 ? .orange : .mint
    }

    private var ramTint: Color {
        switch sample?.memory.pressure {
        case .critical: return .red
        case .warning: return .orange
        default:
            guard let usage = sample?.memory.usagePercentage else { return .secondary }
            return usage >= 90 ? .red : usage >= 75 ? .orange : .mint
        }
    }

    private var thermalTint: Color {
        switch sample?.thermalState {
        case .critical: .red
        case .serious: .orange
        case .fair: .yellow
        default: .mint
        }
    }

}

private struct SystemMetricTrendChart: View {
    let metric: DashboardMetricDetail
    let samples: [SystemMetricsSample]

    private var values: [Double] {
        switch metric {
        case .cpu:
            samples.compactMap(\.cpuUsagePercentage)
        case .ram:
            samples.compactMap { $0.memory.usagePercentage }
        case .network, .ssd, .power, .thermal, .ai:
            []
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Label(AppLocalization.text("Last 60 minutes"), systemImage: "chart.xyaxis.line")
                    .font(.system(size: 10, weight: .semibold))
                Spacer()
                Text(AppLocalization.text(metric.title))
                    .font(.system(size: 8))
                    .foregroundStyle(.secondary)
            }
            GeometryReader { geometry in
                ZStack {
                    if values.count >= 3 {
                        trendPath(values, width: geometry.size.width, height: geometry.size.height)
                            .stroke(
                                metric.trendTint,
                                style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round))
                    } else {
                        Text(AppLocalization.text("Collecting history…"))
                            .font(.system(size: 8))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 42)
        }
    }

    private func trendPath(_ values: [Double], width: CGFloat, height: CGFloat) -> Path {
        var path = Path()
        for (index, value) in values.enumerated() {
            let x = CGFloat(index) / CGFloat(max(values.count - 1, 1)) * width
            let y = height - CGFloat(min(max(value, 0), 100) / 100) * height
            index == 0 ? path.move(to: CGPoint(x: x, y: y)) : path.addLine(to: CGPoint(x: x, y: y))
        }
        return path
    }
}

private struct DashboardDetailRow: View {
    let label: String
    let value: String
    var tint: Color = .primary

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(tint)
                .monospacedDigit()
        }
    }
}

private struct SystemTopProcessesList: View {
    let processes: [SystemProcessMetric]
    let sort: SystemProcessSort

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(AppLocalization.text("Top 3 %@ processes", AppLocalization.text(sort.label)), systemImage: "list.number")
                .font(.system(size: 10, weight: .semibold))

            if processes.isEmpty {
                Text(AppLocalization.text("Reading accessible processes…"))
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            } else {
                ForEach(processes) { process in
                    HStack(spacing: 6) {
                        Text(process.name)
                            .font(.system(size: 9, weight: .medium))
                            .lineLimit(1)
                        Spacer()
                        Text(
                            sort == .cpu
                                ? NumberFormatting.formatCoreUsage(process.cpuUsagePercentage)
                                : NumberFormatting.formatBytes(process.memoryBytes)
                        )
                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}
