import SwiftUI

struct AIUsageDetailsView: View {
    let service: MultiProviderUsageService

    var body: some View {
        let profiles = service.codexProfileUsage
        VStack(alignment: .leading, spacing: 9) {
            if profiles.count > 3 {
                ScrollView {
                    providerRows(profiles: profiles)
                }
                .frame(height: 248)
            } else {
                providerRows(profiles: profiles)
            }

            let history = service.availableProviders.map {
                AIUsageHistorySeries(provider: $0, points: service.usageHistory(for: $0))
            }
            if !history.isEmpty {
                AIUsageTrendChart(series: history)
            }
        }
    }

    private func providerRows(profiles: [CodexProfileUsage]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            providerHeader(
                .codex,
                subtitle: profiles.count > 1 ? AppLocalization.text("%@ profiles", profiles.count.formatted()) : nil
            )
            if profiles.isEmpty {
                usageRows(service.usageData(for: .codex))
            } else {
                ForEach(profiles) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        let name = entry.profile.displayName == "Default"
                            ? AppLocalization.text("Default") : entry.profile.displayName
                        Text(name)
                            .font(.system(size: 10, weight: .semibold))
                            .lineLimit(1)
                            .help(name)
                        if entry.profile.isEnabled {
                            usageRows(entry.data)
                        } else {
                            availabilityText("Profile monitoring disabled")
                        }
                    }
                }
            }
            Divider()
            providerHeader(.claudeCode)
            usageRows(service.usageData(for: .claudeCode))
        }
    }

    private func providerHeader(_ provider: CLIProvider, subtitle: String? = nil) -> some View {
        HStack(spacing: 6) {
            ProviderIconView(provider: provider, size: 13)
            Text(provider.rawValue).font(.system(size: 11, weight: .semibold))
            Spacer()
            if let subtitle {
                Text(subtitle).font(.system(size: 9)).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func usageRows(_ data: ProviderUsageData) -> some View {
        if data.isAvailable {
            if !data.isEstimated {
                ForEach(OverlayUsagePresentation.windowBuckets(for: data)) { bucket in
                    HStack(spacing: 4) {
                        Text(AppLocalization.text("\(bucket.label) remaining")).foregroundStyle(.secondary)
                        Spacer()
                        if let reset = bucket.resetsAt, reset > Date() {
                            Text(AppLocalization.text(
                                "Resets in %@", DurationFormatting.compactReset(reset.timeIntervalSinceNow)
                            ))
                                .foregroundStyle(.secondary)
                        }
                        Text("\(bucket.percentage)%")
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.usageTint(for: Double(bucket.percentage)))
                    }
                    .font(.system(size: 10))
                    .monospacedDigit()
                }
            }
            if let tokens = data.tokenCount {
                metric(
                    data.tokenCountLabel ?? "Tokens used",
                    NumberFormatting.formatTokenCount(tokens),
                    exactValue: tokens.formatted()
                )
            }
            if data.provider == .codex {
                metric("Remaining credits", data.creditsInfo?.balanceDisplay ?? "Unavailable")
                if let resets = data.creditsInfo?.resetCreditsAvailable, resets > 0 {
                    metric("Full resets available", resets.formatted())
                }
            }
        } else {
            availabilityText(
                data.isLoading || service.isDetectingProviders ? "Reading usage…"
                    : data.error != nil ? "Usage unavailable. Refresh to retry."
                    : "No usage data available"
            )
        }
    }

    private func metric(_ title: String, _ value: String, exactValue: String? = nil) -> some View {
        HStack {
            Text(AppLocalization.text(title)).foregroundStyle(.secondary)
            Spacer()
            let valueText = Text(AppLocalization.text(value)).fontWeight(.semibold).monospacedDigit()
            if let exactValue {
                valueText.help(exactValue)
            } else {
                valueText
            }
        }
        .font(.system(size: 10))
    }

    private func availabilityText(_ value: String) -> some View {
        Text(AppLocalization.text(value))
            .font(.system(size: 9))
            .foregroundStyle(.secondary)
    }
}
