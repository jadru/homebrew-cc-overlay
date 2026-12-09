# v1.2.1

> [한국어](RELEASE_NOTES_KO.md)

- Fix a startup crash in the Homebrew app when macOS prefers Korean by loading translations from the installed app bundle.
- Keep the running Homebrew app bundle available until the updated app is ready to take over.

---

# v1.2.0

## Menu bar controls and clearer AI limits

> [한국어](RELEASE_NOTES_KO.md)

- Open the dashboard or Settings, toggle the overlay, and quit from the menu bar.
- Compare Codex and Claude Code in the dashboard. Each summary uses the tighter reported 5-hour or weekly limit.
- See Codex account profiles, lifetime tokens when reported, and remaining credits in AI details. Hover over compact token counts for exact values.
- Read the overlay, system dashboard, and recommendation in Korean when Korean is preferred.
- Monitor Claude transcripts without exhausting open file descriptors. The AI history chart uses a simpler rendering path and compact values stay on one line.

---

# v1.1.1

## Reliable Dashboard Settings

> [한국어](RELEASE_NOTES_KO.md)

- **Native Settings entry point** — The dashboard gear and the unavailable-state Settings control now use SwiftUI's native Settings link instead of an inactive responder-chain selector.
- **Reliable hit target** — The dashboard gear uses its full 44-point visual target, so opening Settings no longer depends on clicking precisely on the glyph.

---

# v1.1.0

## Capacity Copilot and Flexible Overlay Layouts

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Next action for every run** — The dashboard combines Mac readiness with provider capacity to recommend Run now, Run with caution, Refresh, Set up, Switch, Use reset, Wait for headroom, or Wait for Mac. It explains the reason, confidence, recommended provider, and next safe time when one is known.
- **Mac-first safety order** — Critical memory pressure and thermal state take precedence over provider recommendations. Warning pressure, serious thermal state, CPU or memory at 90%+, and less than 10 GiB free storage surface as an explicit caution state.
- **Three persistent layouts** — Choose horizontal, vertical, or two-column overlay layouts from the right-click Layout menu or Settings. Existing `systemMonitor` preferences migrate safely to horizontal, and the choice persists after restart.
- **AI trend in the popover** — AI usage details now include the dashboard's shared 48-point, seven-day multi-provider headroom chart and a stable empty state while local history is building.
- **Private project activity** — Usage details show the top three local projects in the last 24 hours and can reveal the full list. Codex uses positive local token-counter changes only and never displays a dollar cost. Claude estimates are labeled as local API-equivalent estimates.
- **Safer compact network text** — Transfer units stay on one line in every layout, preventing the network metric from expanding or clipping the overlay.

### Privacy boundary

- Project labels use only the final directory name. Raw paths, conversation content, and token ledgers are not newly stored, added to safe diagnostics, or added to CSV exports.
- A malformed local record or safe read-limit stop reports a non-blocking project-insight notice while provider limit monitoring continues.

---

# v1.0.1

## Edge-to-Edge Overlay Placement

> [한국어](RELEASE_NOTES_KO.md)

- **Physical display boundaries** — The floating overlay now aligns with every edge of the actual display, rather than stopping at the Dock or menu-bar safe area.
- **Stable edge alignment** — Dragging and size changes preserve an edge-aligned position while keeping the full overlay visible on its current display.

---

# v1.0.0

## System Capacity Overlay

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **One capacity surface** — The floating bar now shows CPU, RAM, network, SSD free space, and the tightest available Codex or Claude Code limit. It remains useful with no configured provider.
- **Focused details and on-demand dashboard** — Click a compact-bar metric for its details; use the trailing dashboard button for storage, battery when present, thermal state, 60-minute CPU and memory trends, and the top three accessible processes by CPU or RAM.
- **AI headroom trend** — The on-demand dashboard plots up to seven days of locally stored Codex and Claude Code headroom history.
- **Local-only collection** — System data refreshes every two seconds, or every five seconds in Low Power Mode, and remains only in a 60-minute in-memory buffer.
- **Focused alerts** — Existing AI threshold alerts remain. Memory pressure and serious thermal state alert once per incident and re-arm after normal recovery.
- **Focused presentation** — New defaults show the overlay in every app; developer-tools-only remains available in Settings. Click-through, drag bounds, full-screen behavior, and Reduce Motion support remain.
- **Migration** — Existing provider, update, login-start, and shortcut preferences are retained. The migration removes the retired experience's local data and sets the system monitor to the new default.

### Update note

Current releases do not use a Homebrew background service. Update with `brew upgrade cc-overlay`; enable **Launch at login** in the app if you want automatic startup.

---

# v0.13.1

## Reliable In-App Updates

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **PATH-independent Homebrew updates** — Finds the standard Apple Silicon and Intel Homebrew executables even when a menu bar app inherits no terminal PATH.
- **Safer update recovery** — Refuses to update manually installed copies, times out stalled Homebrew commands, and keeps failure details concise.
- **Verified app handoff** — Keeps the current app running until the upgraded app finishes initializing successfully.
- **More resilient update checks** — Retries transient GitHub release-check failures and applies a request timeout.

---

# v0.13.0

## Unlimited Codex CLI Profiles and Token Activity

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Unlimited Codex CLI profiles** — Adds any number of isolated `CODEX_HOME` profiles, with enable, select, sign-in, and remove controls that never delete the underlying credential directory.
- **Per-account headroom and token activity** — Reads official Codex app-server rate limits and exact activity totals for today and the last seven days without presenting activity as a token allowance.
- **Manual switching with a best-account hint** — Keeps account rotation under user control while showing which enabled profile currently has the most headroom.
- **Profile-aware terminal runs** — Launches Codex CLI and login sessions with the selected profile's `CODEX_HOME`; the Codex desktop GUI login is intentionally left unchanged.
- **Bounded background refresh** — Refreshes the selected account at the configured interval, other accounts every five minutes, and no more than three profiles concurrently.
- **Migration and scale coverage** — Migrates the existing `~/.codex` login into a default profile and verifies zero, one, two, five, and twenty-profile states.

---

# v0.12.1

## Reliable In-App Updates

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **PATH-independent Homebrew discovery** — Finds the standard Apple Silicon and Intel Homebrew executables even when a menu bar app inherits no terminal PATH.
- **Shell-free update commands** — Runs the resolved Homebrew executable directly instead of routing update commands through `/bin/bash`.
- **Consistent verification and restart** — Uses the same resolved executable to confirm the installed app version before offering a restart.
- **Actionable failures** — Keeps Homebrew output concise and explains how to recover when Homebrew is not installed.

---

# v0.12.0

## Guided Runs and Provider Health

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Codex-first routing** — Makes Codex the default provider when the selected task safely fits, while retaining a highest-headroom strategy and Claude Code fallback.
- **Expiry-aware Full Resets** — Reads official reset-credit details from current Codex app-server builds, shows the next expiration, ignores expired details, and uses an expiring applicable reset instead of preserving it past usefulness.
- **Activation Doctor** — Distinguishes a missing CLI, required sign-in, stale data, provider-response changes, and healthy connections, with direct recovery actions.
- **Real Run / Switch actions** — Opens Claude Code or Codex in Terminal or iTerm2 at the active project, with a safe command-copy fallback.
- **Outcome learning** — Tracks completed runs, limit hits, provider switches, resets, and cancellations locally so task-fit estimates can improve from actual outcomes.
- **Explainable recommendations** — Shows the headroom, task fit, data quality, and alternatives behind each Run / Wait / Switch recommendation.
- **Full Reset policy** — Lets users balance resets, preserve the last banked reset, or prefer a reset before switching.
- **Private trends and forecast** — Adds a seven-day local headroom chart and an active-pace estimate for time to limit.
- **Provider health** — Adds connection state, last success, response time, consecutive failures, recovery, and recheck controls to Settings.

---

# v0.11.0

## Decide Before You Run

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Run / Wait / Switch guidance** — Turns connected provider windows and pace into one actionable recommendation.
- **Confidence and stale guard** — Labels live, estimated, mixed, and stale inputs and refuses to recommend from expired data.
- **Task-fit learning** — Uses privacy-local consumption bursts to learn whether small, medium, or large work is likely to fit.
- **Decision actions** — Copies the recommended CLI command, schedules reset reminders, and captures local helpful/not-helpful feedback.
- **Codex Full Resets** — Parses banked reset credits, shows availability, and recommends opening Codex Usage when a reset is ready.
- **First-run setup** — Explains local-only data handling, provider detection, and overlay controls before monitoring begins.
- **Privacy-safe support** — Copies diagnostics without credentials, usage history, project names, or local paths.
- **Product feedback loop** — Adds in-app feedback entry points and structured GitHub forms for problem, intent, and pricing research.
- **Launch foundation** — Ships the conversion-focused website, privacy-aware analytics, 90-day scorecard, launch kit, and business-model gates.

---

# v0.10.7

## Reliable Launch at Login After Updates

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Version-aware Login Item registration** — Records which app version registered Launch at login.
- **Automatic path repair** — Replaces stale Homebrew Cellar Login Item paths with the currently installed app after an upgrade.
- **Preference-safe recovery** — Repairs registration only when Launch at login is enabled and leaves disabled users untouched.
- **Regression coverage** — Verifies disabled, current, stale, and missing Login Item states.

---

# v0.10.6

## Reliable Homebrew Resources and Full-Width Weekly Meter

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Reliable packaged resources** — Loads provider icons from the installed app bundle instead of SwiftPM's build-directory fallback.
- **Full-width weekly meter** — Expands the collapsed overlay graph when 7D is the only visible rate-limit window.
- **Safer legacy cleanup** — Removes the obsolete LaunchAgent without invoking an unsupported Homebrew service.
- **Stronger Formula checks** — Verifies both provider icons are present after installation.

---

# v0.10.5

## Reliable Release Checks and Overlay Movement

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Rate-limit-free update checks** — Resolves the latest release through GitHub's redirect endpoint instead of the unauthenticated API quota.
- **Readable long countdowns** — Displays reset times as days and hours above 24 hours, otherwise hours and minutes.
- **Conflict-free overlay movement** — Delays hover expansion so immediate press-drag moves the collapsed pill without changing its frame.
- **Safe interaction priority** — Preserves expanded controls and the Start expanded preference while suppressing expansion during movement.

---

# v0.10.4

## Compact Codex Weekly Layout

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Content-aware panel height** — Uses a compact menu panel when Codex exposes only the weekly window.
- **Focused limits** — Hides the unused Spark limit from the menu timeline while preserving other additional limits.
- **Responsive density** — Keeps the standard panel height when both 5H and 7D windows are available.

---

# v0.10.3

## Reliable In-App Updates

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Accurate version checks** — Uses the installed app bundle version instead of stale source metadata.
- **Verified upgrades** — Confirms Homebrew installed the requested version before offering a restart.
- **Safe restarts** — Revalidates the installed bundle and displays update failures in the menu bar.
- **asdf Codex detection** — Detects Codex CLI installations managed through asdf.

---

# v0.10.0

## Reliable Usage, Native Overlay, Signed Distribution

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Trustworthy provider lifecycle** — Provider detection now revalidates credentials, removes revoked providers, and clears stale Codex snapshots.
- **Strict usage parsing** — Malformed Claude OAuth payloads fail visibly instead of appearing as a valid zero-usage state.
- **Focused Codex support** — Removed the unsupported API-key billing path; Codex usage now relies on the CLI's ChatGPT OAuth session.
- **Transparent estimates** — JSONL fallback data is labeled consistently across the menu bar and overlay.
- **Release-grade artifacts** — CI validates tests, Formula syntax, app metadata, resources, signing, notarization, and the packaged zip before publishing.

### Distribution

- The release archive now contains a complete `CC-Overlay.app` with provider icons and no Finder metadata side files.
- Homebrew installs the signed app bundle without replacing its distribution signature.

---

# v0.9.1

## Launch Reliability: macOS 15 Brew Recovery, Safer Startup, Codex GUI Overlay

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **macOS 15 Homebrew recovery guidance** — Added a documented cleanup/reinstall path for users stuck on the old `opt_bin` LaunchAgent after upgrading from `0.8.x`
- **Safer notification startup** — `CostAlertManager` now resolves `UNUserNotificationCenter` lazily so launch no longer depends on notification center initialization during app startup
- **Codex GUI overlay whitelist** — Codex desktop helper bundle IDs are now accepted so the floating overlay stays visible when Codex helper processes own focus events
- **Regression coverage** — Added tests for lazy notification-center resolution and Codex helper whitelist handling

### Release Notes

- Source version metadata now matches the shipped release (`0.9.1`) instead of the stale `0.8.0` value left in the app bundle metadata
- Release automation (`.github/workflows/release.yml`) will build/tag/package the macOS artifact and sync the Homebrew formula to the tap on tag push
- For this release, create/push tag: `v0.9.1`

---

# v0.8.0

## Menubar Refresh, Overlay Navigation, Provider Parsing Hardening

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Menubar redesign** — Wider scrollable panel, clearer provider header, quick action cluster, and richer empty-state guidance
- **Cross-provider summary cards** — New compact/standard provider summary cards for fast comparison across Claude Code and Codex
- **Overlay drill-down** — Expanded pill now supports provider selection, pinned expansion, session reset/last-active details, and better stale-state cues
- **Settings cleanup** — App settings are regrouped into clearer sections, with advanced credentials and fallback tuning hidden behind disclosure controls
- **Claude OAuth parsing hardening** — OAuth usage parsing now handles nested payload shapes, safer malformed responses, normalized plan identifiers, and Keychain access-denied handling
- **Better limit normalization** — Claude fallback estimation now uses detected plan tiers and session exhaustion prediction; Codex gauges now reflect the most constrained active window with friendlier labels
- **Regression coverage** — Added focused tests for OAuth response parsing and provider usage normalization

### Brew Release Notes

- Release automation (`.github/workflows/release.yml`) updates Homebrew formula URL/SHA automatically from tag and syncs to the tap repo
- For this release, create/push tag: `v0.8.0`

---

# v0.7.0

## Quick Wins: Stability, Security, Accessibility

> [한국어](RELEASE_NOTES_KO.md)

### Highlights

- **Provider architecture hardening** — `fetchUsage()` became an explicit provider protocol contract.
- **Cost budget controls in Settings** — Added Claude plan tier picker and custom weighted limit input
- **Stale data indicator** — Menu bar and floating pill now show stale-state warning when data is older than `2x refresh interval`
- **Custom alert thresholds** — Warning/Critical thresholds are now user-configurable in Settings and used by alert notifications
- **API key security migration** — Codex manual API keys moved from plain UserDefaults into Keychain with automatic legacy migration
- **VoiceOver improvements** — Accessibility labels/values added for menu bar status, overlay status, and refresh action

### Brew Release Notes

- Release automation (`.github/workflows/release.yml`) updates Homebrew formula URL/SHA automatically from tag and syncs to tap repo
- For this release, create/push tag: `v0.7.0`

---

# v0.6.0

## Homebrew OTA Auto-Update

> [한국어](RELEASE_NOTES_KO.md)

### New Features

- **Automatic update check** — Checks GitHub Releases API on app launch (after 3s delay) and every 24 hours for new versions
- **Menu bar update badge** — Blue dot appears on the menu bar icon when an update is available
- **Update banner** — In-app banner in the menu bar dropdown with three states:
  - **Update available** (blue) — Shows new version with "Update Now" / dismiss buttons
  - **Installing** — Progress indicator during `brew update && brew upgrade`
  - **Ready to restart** (green) — "Restart Now" / "Later" buttons after successful install
- **Settings > Updates section** — Toggle automatic updates, view current version, last check time, and manual "Check for Updates" button with live status indicator
- **CI version injection** — Release workflow now auto-injects version from git tag into source before building

### Internal

- Added `AppConstants.version`, `AppConstants.githubRepo`, `AppConstants.updateCheckInterval` constants
- Added `AppSettings.autoUpdateEnabled` (Bool) and `AppSettings.lastUpdateCheck` (Date?) with UserDefaults backing
- New `UpdateService` (`@Observable @MainActor`) — GitHub API check, semantic version comparison, brew update/upgrade via `/bin/bash -l -c`, restart via `brew services restart`

> Historical note: the Homebrew service path above was retired in v0.10.6. Current releases do not install or restart a Homebrew service; use the app's verified update handoff and **Launch at login** instead.
- New `UpdateBannerView` — Follows `ErrorBannerView` glass-effect pattern with blue/green tints
- Updated `MenuBarLabel`, `MenuBarView`, `SettingsView`, `CCOverlayApp`, `AppDelegate`, `WindowCoordinator` to wire `UpdateService` through the app lifecycle
- Added "Inject version" step to `.github/workflows/release.yml`

### Files Changed

- Modified: 10 files
- Added: 2 files

---

# v0.5.0

## Multi-Provider: Codex CLI Support

> [한국어](RELEASE_NOTES_KO.md)

### New Features

- **Multi-provider architecture** — CC-Overlay now monitors both **Claude Code** and **OpenAI Codex CLI** usage simultaneously
- **Automatic CLI detection** — Detects installed CLIs (Claude Code via `~/.claude`, Codex via Homebrew/npm/`~/.local/bin`) and their OAuth credentials
- **Codex CLI integration** — Real-time usage monitoring via OpenAI API: rate limits, credit balance, cost estimates
- **Provider tab sidebar** — Switch between Claude Code and Codex views in the menu bar dropdown
- **Provider badges** — Visual status indicators for each provider (active, unavailable, warning)
- **Codex credits card** — Displays plan type, credit balance, and extra usage status
- **Codex rate windows card** — Daily/weekly rate limit breakdown with reset timers
- **Provider-specific settings** — Enable/disable each provider independently; manual Codex API key option

### Improvements

- **Normalized usage model** — `ProviderUsageData` provides a unified data structure for any CLI provider
- **Critical provider tracking** — Floating pill and menu bar automatically show the provider closest to its limits
- **Backward-compatible** — Existing Claude Code-only users see no UI changes; Codex features appear only when detected

### Internal

- Added `CLIProvider` enum (`.claudeCode`, `.codex`) and `BillingMode` enum
- Added `ProviderUsageData`, `RateBucket`, `CostSummary`, `CreditsDisplayInfo`, `DetailedRateWindow` models
- New `MultiProviderUsageService` coordinator managing per-provider services
- New `ClaudeCodeProviderService` wrapping existing `UsageDataService`
- New Codex service layer: `CodexDetector`, `CodexOAuthService`, `CodexProviderService`, `OpenAIAPIService`, `OpenAICostCalculator`
- New UI components: `ProviderTabSidebar`, `ProviderBadge`, `ProviderSectionView`, `CreditsInfoCardView`, `RateWindowsCardView`
- Added `cc-overlay.entitlements` for network client capability
- Removed bundled `CC-Overlay.app` binary from source tree

### Files Changed

- Modified: 17 files
- Added: 10 files
- Deleted: 2 files
