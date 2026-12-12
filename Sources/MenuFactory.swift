//
//  MenuFactory.swift
//

import AppKit

enum MenuFactory {

    static func makeMainMenu() -> NSMenu {
        let mainMenu = NSMenu()
        mainMenu.addItem(appMenuItem())
        mainMenu.addItem(editMenuItem())
        mainMenu.addItem(viewMenuItem())
        mainMenu.addItem(windowMenuItem())
        mainMenu.addItem(helpMenuItem())
        return mainMenu
    }

    // MARK: - 应用菜单

    private static func appMenuItem() -> NSMenuItem {
        let item = NSMenuItem()
        let menu = NSMenu(title: "小红书")

        let about = menu.addItem(
            withTitle: "关于 小红书",
            action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
            keyEquivalent: ""
        )
        about.target = NSApp

        let preferences = menu.addItem(
            withTitle: "外观与阅读设置…",
            action: #selector(AppDelegate.openSettings(_:)),
            keyEquivalent: ","
        )
        preferences.target = NSApp.delegate

        menu.addItem(.separator())

        let hide = menu.addItem(
            withTitle: "隐藏 小红书",
            action: #selector(NSApplication.hide(_:)),
            keyEquivalent: "h"
        )
        hide.target = NSApp

        let hideOthers = menu.addItem(
            withTitle: "隐藏其他",
            action: #selector(NSApplication.hideOtherApplications(_:)),
            keyEquivalent: "h"
        )
        hideOthers.keyEquivalentModifierMask = [.command, .option]
        hideOthers.target = NSApp

        let showAll = menu.addItem(
            withTitle: "显示全部",
            action: #selector(NSApplication.unhideAllApplications(_:)),
            keyEquivalent: ""
        )
        showAll.target = NSApp

        menu.addItem(.separator())

        let quit = menu.addItem(
            withTitle: "退出 小红书",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        quit.target = NSApp

        item.submenu = menu
        return item
    }

    // MARK: - 编辑菜单（WKWebView 的复制/粘贴依赖它）

    private static func editMenuItem() -> NSMenuItem {
        let item = NSMenuItem()
        let menu = NSMenu(title: "编辑")

        menu.addItem(withTitle: "撤销", action: Selector(("undo:")), keyEquivalent: "z")
        menu.addItem(withTitle: "重做", action: Selector(("redo:")), keyEquivalent: "Z")
        menu.addItem(.separator())
        menu.addItem(withTitle: "剪切", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        menu.addItem(withTitle: "拷贝", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        menu.addItem(withTitle: "粘贴", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        menu.addItem(withTitle: "全选", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")

        item.submenu = menu
        return item
    }

    // MARK: - 显示菜单

    private static func viewMenuItem() -> NSMenuItem {
        let item = NSMenuItem()
        let menu = NSMenu(title: "显示")

        menu.addItem(
            withTitle: "后退",
            action: #selector(WebViewController.goBack(_:)),
            keyEquivalent: "["
        )
        menu.addItem(
            withTitle: "前进",
            action: #selector(WebViewController.goForward(_:)),
            keyEquivalent: "]"
        )

        menu.addItem(.separator())

        menu.addItem(
            withTitle: "刷新",
            action: #selector(WebViewController.reloadPage(_:)),
            keyEquivalent: "r"
        )
        menu.addItem(
            withTitle: "强制刷新",
            action: #selector(WebViewController.forceReloadPage(_:)),
            keyEquivalent: "R"
        )

        menu.addItem(.separator())

        menu.addItem(
            withTitle: "回到首页",
            action: #selector(WebViewController.goHome(_:)),
            keyEquivalent: "H"
        )
        menu.addItem(
            withTitle: "在浏览器中打开",
            action: #selector(WebViewController.openInBrowser(_:)),
            keyEquivalent: "O"
        )

        menu.addItem(.separator())

        menu.addItem(
            withTitle: "放大",
            action: #selector(WebViewController.zoomIn(_:)),
            keyEquivalent: "+"
        )
        // ⌘= 与 ⌘+ 等价，作为隐藏的备选键位。
        let zoomInAlt = menu.addItem(
            withTitle: "放大",
            action: #selector(WebViewController.zoomIn(_:)),
            keyEquivalent: "="
        )
        zoomInAlt.isAlternate = true
        zoomInAlt.isHidden = true

        menu.addItem(
            withTitle: "缩小",
            action: #selector(WebViewController.zoomOut(_:)),
            keyEquivalent: "-"
        )
        menu.addItem(
            withTitle: "实际大小",
            action: #selector(WebViewController.resetZoom(_:)),
            keyEquivalent: "0"
        )

        menu.addItem(.separator())

        let backToReading = menu.addItem(
            withTitle: "返回阅读",
            action: #selector(WebViewController.goBackToReading),
            keyEquivalent: "["
        )
        backToReading.toolTip = "从创作者中心回到主站阅读页"

        menu.addItem(
            withTitle: "收起 / 展开侧栏",
            action: #selector(WebViewController.toggleSidebar),
            keyEquivalent: "\\"
        )
        menu.addItem(
            withTitle: "回到顶部",
            action: #selector(WebViewController.scrollToTop(_:)),
            keyEquivalent: "\u{F700}"
        )

        let fullScreen = menu.addItem(
            withTitle: "进入全屏",
            action: #selector(NSWindow.toggleFullScreen(_:)),
            keyEquivalent: "f"
        )
        fullScreen.keyEquivalentModifierMask = [.command, .control]

        item.submenu = menu
        return item
    }

    // MARK: - 窗口菜单

    private static func windowMenuItem() -> NSMenuItem {
        let item = NSMenuItem()
        let menu = NSMenu(title: "窗口")
        item.submenu = menu

        menu.addItem(
            withTitle: "最小化",
            action: #selector(NSWindow.performMiniaturize(_:)),
            keyEquivalent: "m"
        )
        menu.addItem(
            withTitle: "缩放",
            action: #selector(NSWindow.performZoom(_:)),
            keyEquivalent: ""
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: "关闭窗口",
            action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: "w"
        )
        menu.addItem(.separator())
        menu.addItem(
            withTitle: "前置全部窗口",
            action: #selector(NSApplication.arrangeInFront(_:)),
            keyEquivalent: ""
        )

        NSApp.windowsMenu = menu
        return item
    }

    // MARK: - 帮助菜单

    private static func helpMenuItem() -> NSMenuItem {
        let item = NSMenuItem()
        let menu = NSMenu(title: "帮助")
        item.submenu = menu

        let shortcutItem = menu.addItem(withTitle: "快捷键说明", action: nil, keyEquivalent: "")
        let shortcutMenu = NSMenu(title: "快捷键说明")
        let rows: [(String, String)] = [
            ("⌘R", "刷新页面"),
            ("⇧⌘R", "强制刷新（忽略缓存）"),
            ("⌘[ / ⌘]", "后退 / 前进"),
            ("⌘+ / ⌘- / ⌘0", "放大 / 缩小 / 实际大小"),
            ("⇧⌘H", "回到首页"),
            ("⇧⌘O", "在默认浏览器中打开"),
            ("双指左滑 / 右滑", "后退 / 前进"),
            ("⌃⌘F", "全屏"),
        ]
        for (key, desc) in rows {
            let row = NSMenuItem(title: "\(key)    \(desc)", action: nil, keyEquivalent: "")
            row.isEnabled = false
            shortcutMenu.addItem(row)
        }
        shortcutItem.submenu = shortcutMenu

        return item
    }
}
