import AppKit

extension NSScreen {
    var displayID: CGDirectDisplayID {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID) ?? 0
    }
}

final class DisplayManager {
    let device: MTLDevice
    private var windowControllers: [CGDirectDisplayID: DesktopWindowController] = [:]
    private(set) var isRunning: Bool = false

    init() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw DisplayManagerError.noMetalDevice
        }
        self.device = device

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensDidChange(_:)),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    func startAll() {
        isRunning = true
        for screen in NSScreen.screens {
            addController(for: screen)
        }
    }

    func stopAll() {
        isRunning = false
        for controller in windowControllers.values {
            controller.stop()
        }
        windowControllers.removeAll()
    }

    func toggle() {
        if isRunning {
            stopAll()
        } else {
            startAll()
        }
    }

    private func addController(for screen: NSScreen) {
        let id = screen.displayID
        guard windowControllers[id] == nil else { return }
        do {
            let controller = try DesktopWindowController(screen: screen, device: device)
            windowControllers[id] = controller
            controller.start()
        } catch {
            print("FlowDesk: Failed to create controller for display \(id): \(error)")
        }
    }

    @objc private func screensDidChange(_ notification: Notification) {
        guard isRunning else { return }

        let currentScreens = NSScreen.screens
        let currentIDs = Set(currentScreens.map(\.displayID))
        let trackedIDs = Set(windowControllers.keys)

        for removedID in trackedIDs.subtracting(currentIDs) {
            windowControllers[removedID]?.stop()
            windowControllers.removeValue(forKey: removedID)
        }

        for screen in currentScreens {
            let id = screen.displayID
            if trackedIDs.contains(id) {
                windowControllers[id]?.updateFrame()
            } else {
                addController(for: screen)
            }
        }
    }
}

enum DisplayManagerError: Error {
    case noMetalDevice
}
