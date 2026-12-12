//
//  SettingsWindowController.swift
//

import AppKit
import SwiftUI

final class SettingsWindowController: NSWindowController {

    private static var shared: SettingsWindowController?

    static func show() {
        if shared == nil {
            shared = SettingsWindowController()
        }
        guard let controller = shared, let window = controller.window else { return }
        controller.window?.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activateApp()
    }

    init() {
        let root = SettingsView(model: SettingsModel.shared)
        let hosting = NSHostingView(rootView: root)
        hosting.frame = NSRect(x: 0, y: 0, width: 640, height: 620)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 640, height: 620),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "外观与阅读"
        window.contentView = hosting
        window.isReleasedWhenClosed = false
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden

        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
