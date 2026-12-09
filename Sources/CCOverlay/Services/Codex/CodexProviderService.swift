import Foundation
import Observation

@Observable
@MainActor
final class CodexProviderService: BaseProviderService, ProviderServiceProtocol {
    private let codexHome: String
    private let includeProjectUsage: Bool
    private var oauthService: CodexOAuthService?
    private var oauthSnapshot: CodexOAuthService.UsageSnapshot?
    private let appServerService = CodexAppServerService()
    private var codexBinaryPath: String?
    private var accountID: String?
    private var lifetimeTokenCount: Int?
    private var transcriptTokenCount: Int?
    @ObservationIgnored private var transcriptFileStates: [String: CodexTranscriptTokenScanner.FileState] = [:]
    @ObservationIgnored private var transcriptScanTask: Task<Void, Never>?
    @ObservationIgnored private var projectUsageFileStates: [String: CodexProjectUsageScanner.FileState] = [:]
    @ObservationIgnored private var projectUsageScanTask: Task<Void, Never>?
    private var scannedProjectUsageEntries: [ProjectUsageEntry] = []
    private var hasSkippedProjectUsageFiles = false
    private var hasProjectUsageSchemaIssue = false

    init(codexHome: String = AppConstants.codexConfigPath, includeProjectUsage: Bool = true) {
        self.codexHome = codexHome
        self.includeProjectUsage = includeProjectUsage
        super.init(provider: .codex)
    }

    // MARK: - Detection

    /// Local token usage can be displayed independently of the account connection.
    func detect() async -> Bool {
        let detection = CodexDetector.detect(codexHome: codexHome)
        setDetected(detection.isAvailable)
        codexBinaryPath = detection.binaryPath

        let auth = detection.chatgptAuth
        if accountID != auth?.accountId {
            accountID = auth?.accountId
            oauthSnapshot = nil
            oauthService = nil
            lifetimeTokenCount = nil
            transcriptScanTask?.cancel()
            transcriptScanTask = nil
        }
        guard let auth else {
            setAuthenticated(false)
            oauthService = nil
            oauthSnapshot = nil
            return isDetected
        }

        setAuthenticated(true)
        if let oauthService {
            await oauthService.updateAuth(auth)
        } else {
            oauthService = CodexOAuthService(auth: auth)
        }
        return isDetected
    }

    override func revalidate(settings: AppSettings?) async -> Bool {
        await detect()
    }

    // MARK: - Fetch

    func fetchUsage() async {
        // Codex owns token refresh. This process only re-reads and uses its current auth file.
        _ = await detect()
        // Rollouts are local-only and remain useful for project cards even when
        // a user has signed out of the rate-limit endpoint.
        refreshTranscriptTokenCount(codexHome: codexHome)
        if includeProjectUsage { refreshProjectUsage(codexHome: codexHome) }

        guard isAuthenticated, let oauthService else {
            setError("Connect a Codex account to see its rate limits and credits.")
            return
        }

        guard canAttemptNetworkRefresh() else { return }

        do {
            var snapshot = try await oauthService.fetchUsage()
            if let resetCredits = snapshot.rateLimitResetCredits,
               resetCredits.availableCount > 0,
               let codexBinaryPath,
               let details = try? await appServerService.fetchResetCredits(
                   binaryPath: codexBinaryPath,
                   codexHome: codexHome,
                   expectedCount: resetCredits.availableCount
               ) {
                snapshot = Self.enrich(snapshot, with: details)
            }
            trackActivity(newUsedPct: Double(snapshot.primaryWindow?.usedPercent ?? 0))
            oauthSnapshot = snapshot
            markRefreshed()
        } catch {
            let retryAfter: TimeInterval?
            if case let CodexOAuthService.OAuthError.rateLimited(value) = error {
                retryAfter = value
            } else {
                retryAfter = nil
            }
            recordNetworkFailure(retryAfter: retryAfter)
            setError(error.localizedDescription)
        }
    }

    // MARK: - Usage Data

    override var usageData: ProviderUsageData {
        let tokenCount = lifetimeTokenCount ?? transcriptTokenCount
        let tokenCountLabel = lifetimeTokenCount == nil ? "Recent session tokens" : "Lifetime tokens"
        guard isAuthenticated, let snapshot = oauthSnapshot, snapshot.primaryWindow != nil else {
            if let tokenCount {
                return ProviderUsageData(
                    provider: .codex,
                    isAvailable: true,
                    isEstimated: true,
                    usedPercentage: 0,
                    remainingPercentage: 100,
                    primaryWindowLabel: "Tokens",
                    tokenCount: tokenCount,
                    tokenCountLabel: tokenCountLabel,
                    lastActivityAt: lastActivityAt,
                    error: error,
                    lastRefresh: lastRefresh,
                    isLoading: isLoading
                )
            }
            return .empty(for: .codex, error: error, lastRefresh: lastRefresh, isLoading: isLoading)
        }

        let now = Date()
        let primaryUsedPct = Self.displayedUsedPercentage(for: snapshot.primaryWindow, now: now)
        let secondaryUsedPct = Self.displayedUsedPercentage(for: snapshot.secondaryWindow, now: now)
        let remainingPct = 100.0 - primaryUsedPct
        let primaryLabel = Self.normalizedWindowLabel(
            windowSeconds: snapshot.primaryWindow?.limitWindowSeconds ?? 0,
            fallback: "5h"
        )

        let resetsAt = Self.resetDate(for: snapshot.primaryWindow)
        var buckets = [
            RateBucket(
                label: primaryLabel,
                utilization: primaryUsedPct,
                resetsAt: resetsAt,
                isWarning: primaryUsedPct >= AppConstants.warningThresholdPct
            ),
        ]

        if let secondaryWindow = snapshot.secondaryWindow {
            let secondaryLabel = Self.normalizedWindowLabel(
                windowSeconds: secondaryWindow.limitWindowSeconds,
                fallback: "1w"
            )
            buckets.append(RateBucket(
                label: secondaryLabel,
                utilization: secondaryUsedPct,
                resetsAt: Self.resetDate(for: secondaryWindow),
                isWarning: secondaryUsedPct >= AppConstants.warningThresholdPct
            ))
        }

        for limit in snapshot.additionalLimits where limit.primaryWindow != nil {
            guard let window = limit.primaryWindow else { continue }
            let usedPct = Self.displayedUsedPercentage(for: window, now: now)
            buckets.append(RateBucket(
                label: Self.normalizedAdditionalLimitLabel(
                    limitName: limit.limitName,
                    meteredFeature: limit.meteredFeature
                ),
                utilization: usedPct,
                resetsAt: Self.resetDate(for: window),
                isWarning: usedPct >= AppConstants.warningThresholdPct
            ))
        }

        var planName = snapshot.planType.capitalized
        if let credits = snapshot.credits {
            if credits.unlimited {
                planName += " (Unlimited)"
            } else if let balance = credits.balance, balance != "0" {
                planName += " (\(balance))"
            }
        }

        let availableResetCredits = Self.effectiveResetCreditCount(
            snapshot.rateLimitResetCredits,
            now: now
        )
        let creditsDisplay = CreditsDisplayInfo(
            planType: snapshot.planType.capitalized,
            hasCredits: snapshot.credits?.hasCredits ?? false,
            unlimited: snapshot.credits?.unlimited ?? false,
            balance: snapshot.credits?.balance,
            extraUsageEnabled: snapshot.extraUsageEnabled,
            resetCreditsAvailable: availableResetCredits,
            resetCreditsApplicable: min(
                snapshot.rateLimitResetCredits?.applicableAvailableCount ?? 0,
                availableResetCredits
            ),
            resetCreditExpirations: snapshot.rateLimitResetCredits?.credits.compactMap { credit in
                guard credit.status == "available" else { return nil }
                return credit.expiresAt
            } ?? []
        )

        var detailedWindows = [DetailedRateWindow]()
        if let primaryWindow = snapshot.primaryWindow {
            detailedWindows.append(DetailedRateWindow(
                id: "primary",
                label: "Primary (\(primaryLabel))",
                usedPercent: primaryUsedPct,
                remainingPercent: remainingPct,
                windowDuration: primaryLabel,
                resetsAt: resetsAt,
                resetAfterSeconds: primaryWindow.resetAfterSeconds > 0 ? primaryWindow.resetAfterSeconds : nil,
                isPrimary: true
            ))
        }

        if let secondaryWindow = snapshot.secondaryWindow {
            let secondaryLabel = Self.normalizedWindowLabel(
                windowSeconds: secondaryWindow.limitWindowSeconds,
                fallback: "1w"
            )
            detailedWindows.append(DetailedRateWindow(
                id: "secondary",
                label: "Weekly (\(secondaryLabel))",
                usedPercent: secondaryUsedPct,
                remainingPercent: 100.0 - secondaryUsedPct,
                windowDuration: secondaryLabel,
                resetsAt: Self.resetDate(for: secondaryWindow),
                resetAfterSeconds: secondaryWindow.resetAfterSeconds > 0 ? secondaryWindow.resetAfterSeconds : nil,
                isPrimary: false
            ))
        }

        for limit in snapshot.additionalLimits where limit.primaryWindow != nil {
            guard let window = limit.primaryWindow else { continue }
            let label = Self.normalizedAdditionalLimitLabel(
                limitName: limit.limitName,
                meteredFeature: limit.meteredFeature
            )
            let usedPct = Self.displayedUsedPercentage(for: window, now: now)
            detailedWindows.append(DetailedRateWindow(
                id: label,
                label: label,
                usedPercent: usedPct,
                remainingPercent: 100.0 - usedPct,
                windowDuration: "",
                resetsAt: Self.resetDate(for: window),
                resetAfterSeconds: window.resetAfterSeconds > 0 ? window.resetAfterSeconds : nil,
                isPrimary: false
            ))
        }

        return ProviderUsageData(
            provider: .codex,
            isAvailable: true,
            usedPercentage: primaryUsedPct,
            remainingPercentage: remainingPct,
            primaryWindowLabel: primaryLabel,
            resetsAt: resetsAt,
            rateLimitBuckets: buckets,
            planName: planName,
            tokenCount: tokenCount,
            tokenCountLabel: tokenCountLabel,
            creditsInfo: creditsDisplay,
            detailedRateWindows: detailedWindows,
            lastActivityAt: lastActivityAt,
            error: error,
            lastRefresh: lastRefresh,
            isLoading: isLoading
        )
    }

    override func stopMonitoring() {
        super.stopMonitoring()
        transcriptScanTask?.cancel()
        transcriptScanTask = nil
        projectUsageScanTask?.cancel()
        projectUsageScanTask = nil
    }

    override var projectUsageEntries: [ProjectUsageEntry] {
        scannedProjectUsageEntries
    }

    override var projectUsageNotice: String? {
        if hasSkippedProjectUsageFiles {
            return "Some Codex journals were skipped because they exceeded the safe local read limit."
        }
        if hasProjectUsageSchemaIssue {
            return "Some Codex project activity is unavailable because its local journal format changed."
        }
        return nil
    }

    private func refreshTranscriptTokenCount(codexHome: String) {
        guard transcriptScanTask == nil else { return }
        let previousStates = transcriptFileStates
        let binaryPath = codexBinaryPath
        let accountID = self.accountID
        let isAuthenticated = self.isAuthenticated
        transcriptScanTask = Task { [weak self] in
            guard let self else { return }
            if isAuthenticated, let binaryPath,
               let tokens = await self.appServerService.fetchLifetimeTokens(
                   binaryPath: binaryPath,
                   codexHome: codexHome,
                   accountID: accountID
               ) {
                guard !Task.isCancelled else { return }
                self.transcriptScanTask = nil
                self.lifetimeTokenCount = tokens
                if self.oauthSnapshot == nil { self.markLocalRefreshed() }
                return
            }
            guard !Task.isCancelled else { return }
            let result = await Task.detached(priority: .utility) {
                try? CodexTranscriptTokenScanner.scan(
                    codexHome: codexHome,
                    previousStates: previousStates
                )
            }.value

            guard !Task.isCancelled else { return }
            self.transcriptScanTask = nil
            guard let result else { return }
            self.transcriptFileStates = result.fileStates
            self.transcriptTokenCount = result.hasTokenData ? result.cumulativeTokens : nil
            if result.hasTokenData, self.oauthSnapshot == nil {
                self.markLocalRefreshed()
            }
        }
    }

    private func refreshProjectUsage(codexHome: String) {
        guard projectUsageScanTask == nil else { return }
        let previousStates = projectUsageFileStates
        projectUsageScanTask = Task { [weak self] in
            let result = await Task.detached(priority: .utility) {
                try? CodexProjectUsageScanner.scan(
                    codexHome: codexHome,
                    previousStates: previousStates
                )
            }.value

            guard let self, !Task.isCancelled else { return }
            self.projectUsageScanTask = nil
            guard let result else { return }
            self.projectUsageFileStates = result.fileStates
            self.scannedProjectUsageEntries = result.entries
            self.hasSkippedProjectUsageFiles = result.hasSkippedFiles
            self.hasProjectUsageSchemaIssue = result.hasSchemaIssue
        }
    }

    nonisolated static func normalizedWindowLabel(windowSeconds: Int, fallback: String) -> String {
        guard windowSeconds > 0 else { return fallback }

        if windowSeconds % Int(AppConstants.secondsPerDay) == 0 {
            let days = windowSeconds / Int(AppConstants.secondsPerDay)
            return days == 7 ? "1w" : "\(days)d"
        }

        let hours = windowSeconds / 3600
        if hours > 0 {
            return "\(hours)h"
        }

        return "\(windowSeconds / 60)m"
    }

    nonisolated static func enrich(
        _ snapshot: CodexOAuthService.UsageSnapshot,
        with details: CodexOAuthService.RateLimitResetCredits
    ) -> CodexOAuthService.UsageSnapshot {
        let originalApplicable = snapshot.rateLimitResetCredits?.applicableAvailableCount ?? 0
        let mergedResetCredits = CodexOAuthService.RateLimitResetCredits(
            availableCount: details.availableCount,
            applicableAvailableCount: min(originalApplicable, details.availableCount),
            credits: details.credits
        )
        return CodexOAuthService.UsageSnapshot(
            planType: snapshot.planType,
            primaryWindow: snapshot.primaryWindow,
            secondaryWindow: snapshot.secondaryWindow,
            credits: snapshot.credits,
            rateLimitResetCredits: mergedResetCredits,
            additionalLimits: snapshot.additionalLimits,
            fetchedAt: snapshot.fetchedAt,
            extraUsageEnabled: snapshot.extraUsageEnabled
        )
    }

    nonisolated static func effectiveResetCreditCount(
        _ resetCredits: CodexOAuthService.RateLimitResetCredits?,
        now: Date = Date()
    ) -> Int {
        guard let resetCredits else { return 0 }
        let expiredDetailedCredits = resetCredits.credits.filter { credit in
            credit.status == "available" && credit.expiresAt.map { $0 <= now } == true
        }.count
        return max(resetCredits.availableCount - expiredDetailedCredits, 0)
    }

    nonisolated static func normalizedAdditionalLimitLabel(limitName: String, meteredFeature: String?) -> String {
        let candidates = [limitName, meteredFeature ?? ""].map { $0.lowercased() }

        if candidates.contains(where: { $0.contains("spark") }) {
            return "Spark"
        }
        if candidates.contains(where: { $0.contains("sonnet") }) {
            return "Sonnet"
        }

        let trimmed = limitName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Session" : trimmed
    }

    nonisolated static func displayedUsedPercentage(
        for window: CodexOAuthService.RateLimitWindow?,
        now: Date = Date()
    ) -> Double {
        guard let window else { return 0 }
        if window.resetAt > 0 && TimeInterval(window.resetAt) <= now.timeIntervalSince1970 {
            return 0
        }
        return min(max(Double(window.usedPercent), 0), 100)
    }

    private static func resetDate(for window: CodexOAuthService.RateLimitWindow?) -> Date? {
        guard let window, window.resetAt > 0 else { return nil }
        return Date(timeIntervalSince1970: TimeInterval(window.resetAt))
    }
}
