import Foundation

/// Normalized usage data that any CLI provider produces for the UI.
struct ProviderUsageData: Sendable {
    let provider: CLIProvider
    let isAvailable: Bool
    let isEstimated: Bool

    // Primary gauge
    let usedPercentage: Double            // 0-100
    let remainingPercentage: Double       // 0-100
    let primaryWindowLabel: String        // "5h" for Claude, "Daily" / "Credits" for Codex
    let resetsAt: Date?

    // Secondary rate limit buckets
    let rateLimitBuckets: [RateBucket]

    // Plan info
    let planName: String?

    // Cost info
    let estimatedCost: CostSummary?

    // Token breakdown (optional)
    let tokenBreakdown: TokenBreakdownData?
    /// A provider-level token total when a full input/output breakdown is unavailable.
    let tokenCount: Int?
    let tokenCountLabel: String?

    // Enterprise quota (Claude-specific, nil for Codex)
    let enterpriseQuota: EnterpriseQuota?

    // Codex-specific display data (nil for Claude)
    let creditsInfo: CreditsDisplayInfo?
    let detailedRateWindows: [DetailedRateWindow]?

    // Prediction
    let exhaustionPrediction: RateLimitPrediction?

    // State
    let lastActivityAt: Date?     // When tokens were last consumed (nil if unknown)
    let error: String?
    let lastRefresh: Date?
    let isLoading: Bool

    init(
        provider: CLIProvider,
        isAvailable: Bool,
        isEstimated: Bool = false,
        usedPercentage: Double,
        remainingPercentage: Double,
        primaryWindowLabel: String,
        resetsAt: Date? = nil,
        rateLimitBuckets: [RateBucket] = [],
        planName: String? = nil,
        estimatedCost: CostSummary? = nil,
        tokenBreakdown: TokenBreakdownData? = nil,
        tokenCount: Int? = nil,
        tokenCountLabel: String? = nil,
        enterpriseQuota: EnterpriseQuota? = nil,
        creditsInfo: CreditsDisplayInfo? = nil,
        detailedRateWindows: [DetailedRateWindow]? = nil,
        exhaustionPrediction: RateLimitPrediction? = nil,
        lastActivityAt: Date? = nil,
        error: String? = nil,
        lastRefresh: Date? = nil,
        isLoading: Bool = false
    ) {
        self.provider = provider
        self.isAvailable = isAvailable
        self.isEstimated = isEstimated
        self.usedPercentage = usedPercentage
        self.remainingPercentage = remainingPercentage
        self.primaryWindowLabel = primaryWindowLabel
        self.resetsAt = resetsAt
        self.rateLimitBuckets = rateLimitBuckets
        self.planName = planName
        self.estimatedCost = estimatedCost
        self.tokenBreakdown = tokenBreakdown
        self.tokenCount = tokenCount.map { max($0, 0) }
        self.tokenCountLabel = tokenCountLabel
        self.enterpriseQuota = enterpriseQuota
        self.creditsInfo = creditsInfo
        self.detailedRateWindows = detailedRateWindows
        self.exhaustionPrediction = exhaustionPrediction
        self.lastActivityAt = lastActivityAt
        self.error = error
        self.lastRefresh = lastRefresh
        self.isLoading = isLoading
    }

    static func empty(
        for provider: CLIProvider,
        error: String? = nil,
        lastRefresh: Date? = nil,
        isLoading: Bool = false
    ) -> ProviderUsageData {
        ProviderUsageData(
            provider: provider,
            isAvailable: false,
            isEstimated: false,
            usedPercentage: 0,
            remainingPercentage: 100,
            primaryWindowLabel: provider == .claudeCode ? "5h" : "Daily",
            error: error,
            lastRefresh: lastRefresh,
            isLoading: isLoading
        )
    }
}

// MARK: - Sub-types

struct RateBucket: Sendable, Identifiable {
    let id: String
    let label: String
    let utilization: Double   // 0-100
    let resetsAt: Date?
    let isWarning: Bool

    init(label: String, utilization: Double, resetsAt: Date? = nil, isWarning: Bool = false) {
        self.id = label
        self.label = label
        self.utilization = utilization
        self.resetsAt = resetsAt
        self.isWarning = isWarning
    }
}

struct CostSummary: Sendable {
    let windowCost: Double
    let windowLabel: String       // "5h window" or "today"
    let dailyCost: Double
    let dailyLabel: String        // "Today" or "Monthly"
    let breakdown: CostBreakdown?
}

struct TokenBreakdownData: Sendable {
    let title: String
    let usage: TokenUsage
}

struct CreditsDisplayInfo: Sendable {
    let planType: String
    let hasCredits: Bool
    let unlimited: Bool
    let balance: String?
    let extraUsageEnabled: Bool
    let resetCreditsAvailable: Int
    let resetCreditsApplicable: Int
    let resetCreditExpirations: [Date]

    var balanceDisplay: String {
        if unlimited { return "Unlimited" }
        let locale = Locale(identifier: "en_US_POSIX")
        guard let balance, let amount = Decimal(string: balance, locale: locale), !amount.isNaN
        else { return "Unavailable" }
        if abs(amount) < 1 { return "0" }
        return amount.formatted(
            .number.locale(locale).grouping(.never).rounded(rule: .towardZero).precision(.fractionLength(0))
        )
    }

    init(
        planType: String,
        hasCredits: Bool,
        unlimited: Bool,
        balance: String?,
        extraUsageEnabled: Bool,
        resetCreditsAvailable: Int = 0,
        resetCreditsApplicable: Int = 0,
        resetCreditExpirations: [Date] = []
    ) {
        self.planType = planType
        self.hasCredits = hasCredits
        self.unlimited = unlimited
        self.balance = balance
        self.extraUsageEnabled = extraUsageEnabled
        self.resetCreditsAvailable = max(resetCreditsAvailable, 0)
        self.resetCreditsApplicable = max(resetCreditsApplicable, 0)
        self.resetCreditExpirations = resetCreditExpirations.sorted()
    }

    func nextResetCreditExpiration(after now: Date = Date()) -> Date? {
        resetCreditExpirations.first { $0 > now }
    }

    func hasUsableResetCredit(at now: Date = Date()) -> Bool {
        guard resetCreditsApplicable > 0 else { return false }
        return resetCreditExpirations.isEmpty || nextResetCreditExpiration(after: now) != nil
    }

    func resetCreditExpiresSoon(
        at now: Date = Date(),
        threshold: TimeInterval = 24 * 60 * 60
    ) -> Bool {
        guard let expiration = nextResetCreditExpiration(after: now) else { return false }
        return expiration.timeIntervalSince(now) <= threshold
    }
}

struct DetailedRateWindow: Sendable, Identifiable {
    let id: String
    let label: String
    let usedPercent: Double        // 0-100
    let remainingPercent: Double   // 0-100
    let windowDuration: String     // "5h", "7d", etc.
    let resetsAt: Date?
    let resetAfterSeconds: Int?
    let isPrimary: Bool
}
