import XCTest
@testable import CCOverlay

final class ProviderServiceNormalizationTests: XCTestCase {
    func testClaudeDetectedPlanOverridesFallbackLimit() {
        let limit = ClaudeCodeProviderService.resolvedWeightedCostLimit(
            planIdentifier: "max_5",
            fallbackLimit: PlanTier.pro.weightedCostLimit
        )

        XCTAssertEqual(limit, PlanTier.max5.weightedCostLimit)
    }

    func testPlanTierParsesUsageIdentifiers() {
        XCTAssertEqual(PlanTier.fromUsageIdentifier("max_5"), .max5)
        XCTAssertEqual(PlanTier.fromUsageIdentifier("max_20"), .max20)
        XCTAssertEqual(PlanTier.fromUsageIdentifier("enterprise_tier"), .enterprise)
        XCTAssertEqual(PlanTier.fromUsageIdentifier("  pro  "), .pro)
        XCTAssertNil(PlanTier.fromUsageIdentifier("starter"))
    }

    func testClaudeEstimatedPlanNameIsMarked() {
        let name = ClaudeCodeProviderService.resolvedPlanName(
            planIdentifier: "max_5",
            hasAPIData: false
        )

        XCTAssertEqual(name, "Max ($100/mo) (est.)")
    }

    func testClaudeAPIBackedPlanNameIsUnchanged() {
        let name = ClaudeCodeProviderService.resolvedPlanName(
            planIdentifier: "max_5",
            hasAPIData: true
        )

        XCTAssertEqual(name, "Max ($100/mo)")
    }

    func testClaudePredictsSessionMinutesRemaining() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let session = SessionUsage(
            id: "session-1",
            model: "claude-sonnet",
            tokenUsage: TokenUsage(
                inputTokens: 1000,
                outputTokens: 0,
                cacheCreationInputTokens: 0,
                cacheReadInputTokens: 0
            ),
            messageCount: 3,
            firstTimestamp: now.addingTimeInterval(-3600),
            lastTimestamp: now
        )
        let aggregated = AggregatedUsage(
            currentSession: session,
            fiveHourWindow: session.tokenUsage,
            dailyTotal: session.tokenUsage,
            allSessions: [session],
            fiveHourCost: .zero,
            dailyCost: .zero
        )

        let prediction = ClaudeCodeProviderService.predictedSessionExhaustion(
            aggregatedUsage: aggregated,
            limit: 3000,
            now: now
        )

        XCTAssertEqual(prediction?.formattedTimeRemaining, "~2h 0m left")
    }

    func testCodexWeeklyWindowUsesOneWeekLabel() {
        let label = CodexProviderService.normalizedWindowLabel(
            windowSeconds: 7 * 24 * 60 * 60,
            fallback: "7d"
        )

        XCTAssertEqual(label, "1w")
    }

    func testUsageTimelinePrioritizesFiveHourAndSevenDayWindows() {
        let labels = UsageTimelineView.primaryWindowLabels(from: [
            RateBucket(label: "Spark", utilization: 0),
            RateBucket(label: "1w", utilization: 8),
            RateBucket(label: "5h", utilization: 53),
        ])

        XCTAssertEqual(labels, ["5h", "7d"])
    }

    func testUsageTimelineHidesSparkFromAdditionalLimits() {
        let buckets = UsageTimelineView.visibleAdditionalBuckets(from: [
            RateBucket(label: "1w", utilization: 8),
            RateBucket(label: "Spark", utilization: 0),
            RateBucket(label: "Sonnet", utilization: 12),
        ])

        XCTAssertEqual(buckets.map(\.label), ["Sonnet"])
    }

    func testCodexSparkLimitUsesFriendlyLabel() {
        let label = CodexProviderService.normalizedAdditionalLimitLabel(
            limitName: "spark_session",
            meteredFeature: "spark"
        )

        XCTAssertEqual(label, "Spark")
    }

    func testCodexDisplayUsageExpiresAfterReset() {
        let window = CodexOAuthService.RateLimitWindow(
            usedPercent: 100,
            limitWindowSeconds: 5 * 60 * 60,
            resetAfterSeconds: 0,
            resetAt: 1_700_000_000
        )

        XCTAssertEqual(
            CodexProviderService.displayedUsedPercentage(
                for: window,
                now: Date(timeIntervalSince1970: 1_699_999_999)
            ),
            100
        )
        XCTAssertEqual(
            CodexProviderService.displayedUsedPercentage(
                for: window,
                now: Date(timeIntervalSince1970: 1_700_000_001)
            ),
            0
        )
    }

    @MainActor
    func testOverlayShowsFiveHourAndSevenDayBucketsSeparately() {
        let data = ProviderUsageData(
            provider: .codex,
            isAvailable: true,
            usedPercentage: 5,
            remainingPercentage: 95,
            primaryWindowLabel: "5h",
            rateLimitBuckets: [
                RateBucket(label: "5h", utilization: 5),
                RateBucket(label: "1w", utilization: 86, isWarning: true),
                RateBucket(label: "Spark", utilization: 100, isWarning: true),
            ]
        )

        let buckets = OverlayUsagePresentation.windowBuckets(for: data)

        XCTAssertEqual(buckets.map(\.label), ["5H", "7D"])
        XCTAssertEqual(buckets.map(\.percentage), [95, 14])
        XCTAssertEqual(buckets.map(\.showWarning), [false, true])
        XCTAssertEqual(OverlayUsagePresentation.compactValue(for: data), .remainingPercentage(14))
    }

    func testCodexSummaryUsesTheLowerReportedLimitIncludingZero() {
        func codex(fiveHourUsed: Double, weeklyUsed: Double?) -> ProviderUsageData {
            var buckets = [RateBucket(label: "5h", utilization: fiveHourUsed)]
            if let weeklyUsed { buckets.append(RateBucket(label: "7d", utilization: weeklyUsed)) }
            return ProviderUsageData(
                provider: .codex,
                isAvailable: true,
                usedPercentage: fiveHourUsed,
                remainingPercentage: 100 - fiveHourUsed,
                primaryWindowLabel: "5h",
                rateLimitBuckets: buckets,
                tokenCount: 12_000,
                creditsInfo: CreditsDisplayInfo(
                    planType: "Pro", hasCredits: true, unlimited: true, balance: nil, extraUsageEnabled: true
                )
            )
        }

        let scenarios: [(data: ProviderUsageData, remaining: Int)] = [
            (codex(fiveHourUsed: 0, weeklyUsed: 100), 0),
            (codex(fiveHourUsed: 85, weeklyUsed: 20), 15),
            (codex(fiveHourUsed: 20, weeklyUsed: nil), 80),
        ]
        for scenario in scenarios {
            XCTAssertEqual(OverlayUsagePresentation.summaryRemainingPercentage(for: scenario.data), Double(scenario.remaining))
            XCTAssertEqual(OverlayUsagePresentation.compactValue(for: scenario.data), .remainingPercentage(scenario.remaining))
        }
    }

    func testClaudeSummaryUsesItsMostRestrictiveSubscriptionWindow() {
        func claude(fiveHourUsed: Double, weeklyUsed: Double) -> ProviderUsageData {
            ProviderUsageData(
                provider: .claudeCode,
                isAvailable: true,
                usedPercentage: fiveHourUsed,
                remainingPercentage: 100 - fiveHourUsed,
                primaryWindowLabel: "5h",
                rateLimitBuckets: [
                    RateBucket(label: "5h", utilization: fiveHourUsed),
                    RateBucket(label: "1w", utilization: weeklyUsed),
                    RateBucket(label: "Sonnet", utilization: 100),
                ],
                tokenCount: 12_000
            )
        }

        let weeklyLimited = claude(fiveHourUsed: 20, weeklyUsed: 100)
        XCTAssertEqual(OverlayUsagePresentation.summaryRemainingPercentage(for: weeklyLimited), 0)
        XCTAssertEqual(OverlayUsagePresentation.compactValue(for: weeklyLimited), .remainingPercentage(0))

        let sessionLimited = claude(fiveHourUsed: 85, weeklyUsed: 20)
        XCTAssertEqual(OverlayUsagePresentation.summaryRemainingPercentage(for: sessionLimited), 15)
        XCTAssertEqual(OverlayUsagePresentation.compactValue(for: sessionLimited), .remainingPercentage(15))
    }

    func testTokenCountsUseCompactDecimalUnitsThroughTrillions() {
        XCTAssertEqual(NumberFormatting.formatTokenCount(500), "500")
        XCTAssertEqual(NumberFormatting.formatTokenCount(1_234), "1.2K")
        XCTAssertEqual(NumberFormatting.formatTokenCount(1_500_000), "1.5M")
        XCTAssertEqual(NumberFormatting.formatTokenCount(169_345_475_915), "169.3B")
        XCTAssertEqual(NumberFormatting.formatTokenCount(1_500_000_000_000), "1.5T")
    }

    func testRateWindowPaceFlagsFastBurnAgainstResetWindow() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let pace = RateWindowPace.assess(
            label: "5h",
            utilization: 80,
            resetsAt: now.addingTimeInterval(2 * 60 * 60),
            now: now
        )

        XCTAssertEqual(pace.expectedUtilization, 60, accuracy: 0.001)
        XCTAssertEqual(pace.status, .burningFast)
    }

    func testRateWindowPaceRecognizesPlentyLeft() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let pace = RateWindowPace.assess(
            label: "1w",
            utilization: 20,
            resetsAt: now.addingTimeInterval(2 * AppConstants.secondsPerDay),
            now: now
        )

        XCTAssertEqual(pace.expectedUtilization, 71.428_571, accuracy: 0.001)
        XCTAssertEqual(pace.status, .plentyLeft)
    }

    func testRateWindowPaceIsUnavailableWithoutResetTime() {
        let pace = RateWindowPace.assess(
            label: "5h",
            utilization: 25,
            resetsAt: nil
        )

        XCTAssertEqual(pace.expectedUtilization, 0)
        XCTAssertEqual(pace.status, .unavailable)
    }

    @MainActor
    func testOverlayHidesProvidersWithoutUsageData() {
        let usageMap: [CLIProvider: ProviderUsageData] = [
            .claudeCode: .empty(for: .claudeCode),
            .codex: ProviderUsageData(
                provider: .codex,
                isAvailable: true,
                usedPercentage: 15,
                remainingPercentage: 85,
                primaryWindowLabel: "5h"
            ),
        ]

        let providers = OverlayUsagePresentation.visibleProviders(
            activeProviders: [.claudeCode, .codex],
            recentlyActiveProviders: [.claudeCode],
            usageData: { usageMap[$0] ?? .empty(for: $0) }
        )

        XCTAssertEqual(providers, [.codex])
    }

    func testCompactOverlaySeparatesProvidersAndUsesTokenCountsWhenCapacityIsIrrelevant() {
        let tokenUsage = TokenUsage(
            inputTokens: 12_000,
            outputTokens: 300,
            cacheCreationInputTokens: 0,
            cacheReadInputTokens: 5_000
        )
        let usageMap: [CLIProvider: ProviderUsageData] = [
            .claudeCode: ProviderUsageData(
                provider: .claudeCode,
                isAvailable: true,
                isEstimated: true,
                usedPercentage: 40,
                remainingPercentage: 60,
                primaryWindowLabel: "5h",
                tokenBreakdown: TokenBreakdownData(title: "5-Hour Tokens", usage: tokenUsage)
            ),
            .codex: ProviderUsageData(
                provider: .codex,
                isAvailable: true,
                usedPercentage: 55,
                remainingPercentage: 45,
                primaryWindowLabel: "5h"
            ),
        ]

        let providers = OverlayUsagePresentation.compactProviders(
            activeProviders: [.claudeCode, .codex],
            usageData: { usageMap[$0] ?? .empty(for: $0) }
        )

        XCTAssertEqual(providers.map(\.provider), [.codex, .claudeCode])
        XCTAssertEqual(providers.map(\.value.displayText), ["45%", "12.3K"])
        XCTAssertEqual(providers[1].value.accessibilityText, "12.3K tokens")
    }

    @MainActor
    func testStaleThresholdMarksTwoMissedRefreshesAsStale() {
        let settings = AppSettings()
        let previousInterval = settings.refreshInterval
        settings.refreshInterval = 60
        defer {
            settings.refreshInterval = previousInterval
        }

        let service = MultiProviderUsageService()
        service.configure(settings: settings)

        XCTAssertFalse(service.isStale(lastRefresh: Date().addingTimeInterval(-90)))
        XCTAssertTrue(service.isStale(lastRefresh: Date().addingTimeInterval(-121)))
    }
}
