import AppKit
import SwiftUI

final class PreferencesWindowController {
    private var window: NSWindow?
    private var closeDelegate: WindowCloseDelegate?

    func show(isRunning: Binding<Bool>, onQuit: @escaping () -> Void) {
        if let existing = window {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let prefsView = PreferencesView(isRunning: isRunning, onQuit: onQuit)
        let hostingView = NSHostingView(rootView: prefsView)

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 220),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        win.title = "FlowDesk Preferences"
        win.contentView = hostingView
        win.center()
        win.isReleasedWhenClosed = false
        let delegate = WindowCloseDelegate { [weak self] in
            self?.window = nil
            self?.closeDelegate = nil
        }
        self.closeDelegate = delegate
        win.delegate = delegate

        self.window = win
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

private final class WindowCloseDelegate: NSObject, NSWindowDelegate {
    let onClose: () -> Void

    init(onClose: @escaping () -> Void) {
        self.onClose = onClose
    }

    func windowWillClose(_ notification: Notification) {
        onClose()
    }
}
