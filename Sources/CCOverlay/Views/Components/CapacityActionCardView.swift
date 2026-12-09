import SwiftUI

struct CapacityActionCardView: View {
    let decision: CapacityDecision

    var body: some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: iconName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(tint.opacity(0.13), in: RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(decision.kind == .run ? AppLocalization.text("Ready to run") : decision.title)
                        .font(.system(size: 16, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)
                    Spacer(minLength: 0)
                    if let nextSafeLabel {
                        Text(nextSafeLabel)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                Text(decision.detail)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                if let reason = decision.systemReadiness.reasons.first,
                   decision.systemReadiness.status != .unavailable {
                    Text(reason)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(spacing: 10) {
                    if let provider = decision.recommendedProvider {
                        HStack(spacing: 4) {
                            ProviderIconView(provider: provider, size: 11)
                            Text(provider.rawValue)
                        }
                    }
                    Label(confidenceLabel, systemImage: "checkmark.seal")
                }
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.top, 2)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.06), in: RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.medium)
                .strokeBorder(tint.opacity(0.16))
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(AppLocalization.text("Next action"))
    }

    private var nextSafeLabel: String? {
        guard let nextSafeAt = decision.nextSafeAt else {
            return nil
        }
        if nextSafeAt.timeIntervalSinceNow <= 5 { return AppLocalization.text("Now") }
        return AppLocalization.text("Recheck %@", nextSafeAt.formatted(.relative(presentation: .numeric)))
    }

    private var confidenceLabel: String {
        switch decision.confidence {
        case .high: AppLocalization.text("High confidence")
        case .medium: AppLocalization.text("Medium confidence")
        case .low: AppLocalization.text("Low confidence")
        }
    }

    private var iconName: String {
        switch decision.kind {
        case .run: "play.fill"
        case .runWithCaution: "exclamationmark.triangle.fill"
        case .waitForMac, .waitForHeadroom: "pause.fill"
        case .switchProvider: "arrow.left.arrow.right"
        case .useReset: "arrow.counterclockwise.circle.fill"
        case .refresh: "arrow.clockwise"
        case .setup: "wrench.and.screwdriver"
        }
    }

    private var tint: Color {
        switch decision.kind {
        case .run: .mint
        case .switchProvider, .useReset: .brandAccent
        case .runWithCaution: .orange
        case .waitForMac, .waitForHeadroom: .red
        case .refresh, .setup: .secondary
        }
    }
}
