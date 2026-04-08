import AppKit
import SwiftUI

@main
final class FlowDeskApp: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController!
    private var displayManager: DisplayManager!
    private var preferencesWindowController = PreferencesWindowController()

    static func main() {
        let app = NSApplication.shared
        let delegate = FlowDeskApp()
        app.delegate = delegate
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        do {
            displayManager = try DisplayManager()
        } catch {
            let alert = NSAlert()
            alert.messageText = "FlowDesk requires a Metal-compatible GPU."
            alert.informativeText = "\(error)"
            alert.alertStyle = .critical
            alert.runModal()
            NSApp.terminate(nil)
            return
        }

        statusBarController = StatusBarController(
            onToggle: { [weak self] in self?.toggleWallpaper() },
            onPreferences: { [weak self] in self?.showPreferences() },
            onQuit: { NSApp.terminate(nil) }
        )

        toggleWallpaper()
    }

    func applicationWillTerminate(_ notification: Notification) {
        displayManager?.stopAll()
    }

    private func toggleWallpaper() {
        displayManager.toggle()
        statusBarController.updateToggleTitle(isRunning: displayManager.isRunning)
    }

    private func showPreferences() {
        let binding = Binding<Bool>(
            get: { [weak self] in self?.displayManager.isRunning ?? false },
            set: { [weak self] newValue in
                guard let self, self.displayManager.isRunning != newValue else { return }
                self.toggleWallpaper()
            }
        )
        preferencesWindowController.show(isRunning: binding, onQuit: { NSApp.terminate(nil) })
    }
}
