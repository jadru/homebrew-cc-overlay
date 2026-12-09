import SwiftUI

@main
struct CCOverlayApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra("CC-Overlay", systemImage: "gauge.with.dots.needle.50percent") {
            let visibilityAction: OverlayContextMenuAction = appDelegate.settings.showOverlay ? .hideOverlay : .showOverlay
            Button(AppLocalization.text(visibilityAction.title)) {
                appDelegate.toggleOverlay(settings: appDelegate.settings)
            }
            Button(AppLocalization.text(OverlayContextMenuAction.showDashboard.title), action: appDelegate.showDashboard)
            SettingsLink {
                Text(AppLocalization.text("Settings"))
            }
            Divider()
            Button(AppLocalization.text(OverlayContextMenuAction.quitApplication.title)) {
                NSApplication.shared.terminate(nil)
            }
        }
        .menuBarExtraStyle(.menu)

        Settings {
            SettingsView(
                settings: appDelegate.settings,
                multiService: appDelegate.multiService,
                updateService: appDelegate.updateService
            )
        }
        .defaultSize(
            width: DesignTokens.Layout.settingsWidth,
            height: DesignTokens.Layout.settingsHeight
        )
        .commands {
            CommandMenu("Overlay") {
                Button(OverlayContextMenuAction.showOverlay.title, action: appDelegate.showOverlayFromCommand)
                    .keyboardShortcut("s", modifiers: [.command, .shift])
                Button(OverlayContextMenuAction.showDashboard.title, action: appDelegate.showDashboard)
                    .keyboardShortcut("d", modifiers: [.command, .shift])
            }
        }
    }
}
