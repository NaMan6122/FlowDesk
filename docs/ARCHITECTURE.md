# System Architecture

## Technology Stack
- **Language**: Swift + Metal Shading Language (MSL)
- **GPU**: Metal API (Apple Metal 3+)
- **Audio**: CoreAudio / AVFoundation + Accelerate (vDSP for FFT)
- **UI**: AppKit (app lifecycle) + SwiftUI (preferences)
- **Build**: Xcode + XcodeGen, Swift Package Manager

## Module Overview

```
┌─────────────────────────────────────────────────────┐
│                    FlowDeskApp                       │
│              (@main NSApplicationDelegate)            │
├──────────┬──────────────┬───────────────────────────┤
│ StatusBar│ Preferences  │      DisplayManager        │
│Controller│ Window       │  (multi-display lifecycle) │
│          │ (SwiftUI)    │                            │
│          │              ├───────────────────────────┤
│          │              │  DesktopWindowController   │
│          │              │  (one per screen)          │
│          │              │                            │
│          │              │  ┌─────────────────────┐  │
│          │              │  │   DesktopWindow      │  │
│          │              │  │   (NSWindow at       │  │
│          │              │  │    desktop level)    │  │
│          │              │  ├─────────────────────┤  │
│          │              │  │   MTKView            │  │
│          │              │  │   + MetalRenderer    │  │
│          │              │  │   (MTKViewDelegate)  │  │
│          │              │  └─────────────────────┘  │
│          │              └───────────────────────────┘
└──────────┴──────────────────────────────────────────┘
```

## Data Flow

### Phase 1 (Current)
```
Timer (CVDisplayLink via MTKView) → MetalRenderer.draw() → Shader → Display
```

### Phase 2+ (Planned)
```
System Audio → CoreAudio Tap → Ring Buffer → FFT (Accelerate) → Frequency Bands
                                                                      ↓
Cursor Position → Global Mouse Monitor ──────────────────────→ ShaderBridge
                                                                      ↓
Timer → MetalRenderer.draw() → Uniforms (time, audio, cursor) → Shader → Display
```

## Key Design Decisions

| Decision | Rationale |
|----------|-----------|
| AppKit lifecycle (not SwiftUI App) | Need direct control over NSWindow levels, NSStatusItem, no default window |
| MTKView (not raw CAMetalLayer) | Handles vsync, drawables, resize automatically |
| `ignoresMouseEvents = true` on window | Click-through; Phase 3 uses NSEvent global monitor |
| Single MTLDevice, per-renderer MTLCommandQueue | One GPU on Apple Silicon; separate queues for future threading |
| Sandbox disabled | Required for desktop-level windows and system audio capture |

## File Structure
```
FlowDesk/
  FlowDesk/
    App/FlowDeskApp.swift, StatusBarController.swift
    Window/DesktopWindow.swift, DesktopWindowController.swift
    Rendering/MetalRenderer.swift, ShaderTypes.h, Shaders.metal
    Display/DisplayManager.swift
    Preferences/PreferencesView.swift, PreferencesWindowController.swift
    Resources/Assets.xcassets, FlowDesk.entitlements
  FlowDesk-Bridging-Header.h
  project.yml (XcodeGen spec)
  docs/
```
