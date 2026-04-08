import AppKit

final class StatusBarController {
    private let statusItem: NSStatusItem
    private let toggleItem: NSMenuItem
    private let onToggle: () -> Void
    private let onPreferences: () -> Void
    private let onQuit: () -> Void

    init(onToggle: @escaping () -> Void, onPreferences: @escaping () -> Void, onQuit: @escaping () -> Void) {
        self.onToggle = onToggle
        self.onPreferences = onPreferences
        self.onQuit = onQuit

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "drop.fill", accessibilityDescription: "FlowDesk")
        }

        toggleItem = NSMenuItem(title: "Start Wallpaper", action: nil, keyEquivalent: "")

        let menu = NSMenu()
        menu.addItem(toggleItem)
        menu.addItem(.separator())

        let prefsItem = NSMenuItem(title: "Preferences…", action: nil, keyEquivalent: ",")
        menu.addItem(prefsItem)
        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit FlowDesk", action: nil, keyEquivalent: "q")
        menu.addItem(quitItem)

        statusItem.menu = menu

        toggleItem.target = self
        toggleItem.action = #selector(toggleClicked)
        prefsItem.target = self
        prefsItem.action = #selector(preferencesClicked)
        quitItem.target = self
        quitItem.action = #selector(quitClicked)
    }

    func updateToggleTitle(isRunning: Bool) {
        toggleItem.title = isRunning ? "Stop Wallpaper" : "Start Wallpaper"
    }

    @objc private func toggleClicked() {
        onToggle()
    }

    @objc private func preferencesClicked() {
        onPreferences()
    }

    @objc private func quitClicked() {
        onQuit()
    }
}
