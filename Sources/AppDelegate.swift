//
//  AppDelegate.swift
//

import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {

    private var mainWindowController: MainWindowController?

    // MARK: - Lifecycle

    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MenuFactory.makeMainMenu()
    }

    func applicationWillTerminate(_ notification: Notification) {
        // 关闭前再落一次盘，防最后一步改动还在内存里
        ReadingSettingsStore.save(SettingsModel.shared.settings)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        SettingsModel.shared.onChange = { [weak self] settings in
            self?.mainWindowController?.webViewController.applyReadingSettings(settings)
        }
        openMainWindow(nil)

        if UserDefaults.standard.bool(forKey: "debug.openSettings") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                SettingsWindowController.show()
            }
        }
    }

    @objc func openSettings(_ sender: Any?) {
        SettingsWindowController.show()
    }

    /// 支持 `open -a 小红书 <url>` 直接跳到指定页面，也方便自动化测试各页面。
    func application(_ application: NSApplication, open urls: [URL]) {
        guard let url = urls.first,
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else { return }
        openMainWindow(nil)
        mainWindowController?.webViewController.load(url)
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    /// 关闭最后一个窗口时不退出，保留在 Dock 供再次唤起（类似原生社交类客户端行为）。
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openMainWindow(nil)
        return true
    }

    // MARK: - Window

    @objc func openMainWindow(_ sender: Any?) {
        if let controller = mainWindowController, let window = controller.window {
            if window.isMiniaturized { window.deminiaturize(nil) }
            window.makeKeyAndOrderFront(nil)
            NSApp.activateApp()
            return
        }

        let controller = MainWindowController()
        controller.onClose = { [weak self] in
            self?.mainWindowController = nil
        }
        mainWindowController = controller
        controller.showWindow(nil)
        NSApp.activateApp()

        // 从 Dock / 冷启动唤起时，系统有时会晚一拍才把窗口提到当前 Space。
        DispatchQueue.main.async {
            controller.window?.makeKeyAndOrderFront(nil)
            NSApp.activateApp()
        }
    }
}

// MARK: - 兼容性小工具

extension NSApplication {
    /// macOS 14 起 activate(ignoringOtherApps:) 被弃用。
    func activateApp() {
        if #available(macOS 14.0, *) {
            activate()
        } else {
            activate(ignoringOtherApps: true)
        }
    }
}
