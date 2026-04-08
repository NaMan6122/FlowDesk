import AppKit
import MetalKit

final class DesktopWindowController {
    let screen: NSScreen
    let window: DesktopWindow
    let renderer: MetalRenderer
    private let mtkView: MTKView

    init(screen: NSScreen, device: MTLDevice) throws {
        self.screen = screen
        self.window = DesktopWindow(for: screen)

        let view = MTKView(frame: screen.frame, device: device)
        view.colorPixelFormat = .bgra8Unorm
        view.framebufferOnly = true
        view.preferredFramesPerSecond = 60
        view.isPaused = true
        view.enableSetNeedsDisplay = false
        view.layer?.isOpaque = true
        self.mtkView = view

        self.renderer = try MetalRenderer(device: device, pixelFormat: view.colorPixelFormat)
        view.delegate = renderer

        window.contentView = view
    }

    func start() {
        mtkView.isPaused = false
        window.orderFrontRegardless()
    }

    func stop() {
        mtkView.isPaused = true
        window.orderOut(nil)
    }

    func updateFrame() {
        window.setFrame(screen.frame, display: true)
        mtkView.frame = window.contentView?.bounds ?? screen.frame
    }
}
