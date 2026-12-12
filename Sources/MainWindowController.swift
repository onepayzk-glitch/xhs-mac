//
//  MainWindowController.swift
//

import AppKit

final class MainWindowController: NSWindowController, NSWindowDelegate {

    private static let frameAutosaveName = "XHSMainWindow"

    let webViewController = WebViewController()

    /// 只出现在创作者中心的「返回阅读」。
    private var backButton: NSButton?
    private var urlObservation: NSKeyValueObservation?

    /// 窗口关闭回调，由 AppDelegate 接管以释放引用。
    var onClose: (() -> Void)?

    init() {
        let initialSize = NSSize(width: 1200, height: 840)
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        super.init(window: window)

        configure(window)
        window.delegate = self
        window.contentViewController = webViewController

        installTitlebarButtons(on: window)

        webViewController.loadHomeIfNeeded()
        observeCreatorState()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - 标题栏按钮

    /// 把「侧栏」和「外观设置」钉在标题栏右侧。
    /// 之前这两项只能从菜单里找，等于没有入口。
    private func installTitlebarButtons(on window: NSWindow) {
        func makeButton(_ symbol: String, _ tip: String,
                        _ action: Selector, _ target: AnyObject?) -> NSButton {
            let image = NSImage(systemSymbolName: symbol, accessibilityDescription: tip)
            let button = NSButton(image: image ?? NSImage(), target: target, action: action)
            button.bezelStyle = .texturedRounded
            button.isBordered = false
            button.imageScaling = .scaleProportionallyDown
            button.toolTip = tip
            button.contentTintColor = .secondaryLabelColor
            button.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                button.widthAnchor.constraint(equalToConstant: 26),
                button.heightAnchor.constraint(equalToConstant: 22)
            ])
            return button
        }

        /// 带文字标题的按钮：图标 + 文字，用系统圆角边框，
        /// 这样在标题栏里一眼能看出是什么功能，不用去猜图标。
        func makeLabeledButton(_ title: String, _ symbol: String, _ tip: String,
                               _ action: Selector, _ target: AnyObject?) -> NSButton {
            let image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
            let button = NSButton(title: title, target: target, action: action)
            button.image = image
            button.imagePosition = .imageLeading
            button.imageScaling = .scaleProportionallyDown
            button.bezelStyle = .rounded
            button.controlSize = .small
            button.font = .systemFont(ofSize: 12, weight: .medium)
            button.toolTip = tip
            button.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                button.heightAnchor.constraint(equalToConstant: 22)
            ])
            return button
        }

        let sidebarButton = makeButton("sidebar.left", "收起 / 展开侧边栏（⌘\\）",
                                       #selector(WebViewController.toggleSidebar),
                                       webViewController)
        let settingsButton = makeButton("slider.horizontal.3", "外观与阅读设置（⌘,）",
                                        #selector(AppDelegate.openSettings(_:)),
                                        NSApp.delegate as AnyObject?)

        // 创作者中心是独立子域，站内没有回主站的入口，
        // 这里在标题栏给一个「返回阅读」，只在创作者中心出现。
        let backButton = makeLabeledButton("返回阅读", "chevron.backward", "返回阅读 / 回到顶部（⌘[）",
                                          #selector(WebViewController.goBackToReading),
                                          webViewController)
        // 常驻显示、始终可点，并且带文字标题：
        // 只用图标时用户既找不到也不知道是什么。文字按钮占位固定，
        // 不靠 isHidden 切换（NSStackView 重排会让标题栏 accessory 裁掉按钮）。
        backButton.contentTintColor = .labelColor
        self.backButton = backButton

        // 两条路都接上：导航回调负责「换页」，KVO 负责「站内 pushState」。
        // 只要离开主站（创作者中心、外链）就把「返回阅读」露出来，
        // 这些页面本身都没有回主站的入口。
        webViewController.onCreatorStateChange = { [weak self] isOffsite in
            self?.setBackButtonVisible(isOffsite)
        }

        let stack = NSStackView(views: [backButton, sidebarButton, settingsButton])
        stack.orientation = .horizontal
        stack.spacing = 2
        stack.edgeInsets = NSEdgeInsets(top: 0, left: 6, bottom: 0, right: 6)
        stack.translatesAutoresizingMaskIntoConstraints = false

        // NSView 没有 intrinsicContentSize，标题栏 accessory 只认 view.frame。
        // 之前只给 holder 加了宽高约束、frame 仍是 .zero，于是整组按钮被排成 0×0，
        // 表现就是标题栏右侧什么都不显示。这里必须给出真实 frame。
        let holder = NSView(frame: NSRect(x: 0, y: 0, width: 176, height: 28))
        holder.autoresizingMask = [.width, .height]
        holder.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.trailingAnchor.constraint(equalTo: holder.trailingAnchor, constant: -6),
            stack.centerYAnchor.constraint(equalTo: holder.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: holder.leadingAnchor, constant: 6)
        ])

        let accessory = NSTitlebarAccessoryViewController()
        accessory.view = holder
        accessory.layoutAttribute = .right
        window.addTitlebarAccessoryViewController(accessory)
    }

    // MARK: - 窗口外观

    private func configure(_ window: NSWindow) {
        window.title = "小红书"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.titlebarSeparatorStyle = .none
        window.isMovableByWindowBackground = false
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: 960, height: 640)
        window.collectionBehavior.insert(.fullScreenPrimary)
        window.backgroundColor = .xhsChrome

        // 恢复上次的窗口尺寸/位置，首次启动则居中。
        window.setFrameAutosaveName(Self.frameAutosaveName)
        let autosaveKey = "NSWindow Frame \(Self.frameAutosaveName)"
        if UserDefaults.standard.string(forKey: autosaveKey) == nil {
            window.center()
        }
    }

    /// 离开主站（创作者中心、外链）时按钮变成强调色，提示这里有明确出口；
    /// 回到主站恢复常态。文字始终可读，不再用透明度藏东西。
    private func setBackButtonVisible(_ active: Bool) {
        guard let button = backButton else { return }
        button.contentTintColor = active ? .controlAccentColor : .labelColor
    }

    /// 直接盯 webView.url：比依赖导航回调更可靠，
    /// 站内 pushState 与跨子域跳转都能覆盖到。
    private func observeCreatorState() {
        guard let webView = webViewController.webView else { return }
        urlObservation = webView.observe(\.url, options: [.new, .initial]) { [weak self] view, _ in
            let isOffsite = WebViewController.isOffsite(view.url)
            DispatchQueue.main.async { self?.setBackButtonVisible(isOffsite) }
        }
    }

    func windowWillClose(_ notification: Notification) {
        onClose?()
        onClose = nil
    }
}

// MARK: - 配色

extension NSColor {
    /// 从 "#RRGGBB" 生成颜色，用于让窗口底色跟随阅读主题。
    convenience init?(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { text.removeFirst() }
        guard text.count == 6, let value = UInt32(text, radix: 16) else { return nil }
        self.init(srgbRed: CGFloat((value >> 16) & 0xFF) / 255.0,
                  green: CGFloat((value >> 8) & 0xFF) / 255.0,
                  blue: CGFloat(value & 0xFF) / 255.0,
                  alpha: 1)
    }

    /// 标题栏区域底色，浅色模式接近网页白，深色模式接近深灰，减少割裂感。
    static let xhsChrome = NSColor(name: "xhs.chrome") { appearance in
        let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        return isDark ? NSColor(white: 0.09, alpha: 1) : .white
    }
}
