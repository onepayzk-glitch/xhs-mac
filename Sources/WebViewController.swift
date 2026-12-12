//
//  WebViewController.swift
//

import AppKit
import WebKit

final class WebViewController: NSViewController {

    // MARK: - 常量

    static let homeURL = URL(string: "https://www.xiaohongshu.com/explore")!

    private static let minZoom: CGFloat = 0.6
    private static let maxZoom: CGFloat = 2.4
    private static let zoomStep: CGFloat = 0.1

    // MARK: - 视图

    private let progressView = ThinProgressView()
    private(set) var webView: WKWebView!

    private var webTopConstraint: NSLayoutConstraint!
    private var progressTopConstraint: NSLayoutConstraint!

    // MARK: - 状态

    private let badgeHandler = BadgeHandler()
    private var observations: [NSKeyValueObservation] = []
    private var memoryPressureSource: DispatchSourceMemoryPressure?
    private var windowObservers: [NSObjectProtocol] = []
    private var hasLoadedHome = false

    /// 进入创作者中心前的最后一个主站页面。创作者中心是独立子域，
    /// 站内没有回主站的入口，只能靠这个记下来的地址退回去。
    private var lastReadingURL: URL?
    /// 当前是否已经离开主站（创作者中心、外链）；标题栏据此显示「返回阅读」。
    var onCreatorStateChange: ((Bool) -> Void)?
    var isCreatorPage: Bool {
        Self.isOffsite(webView.url)
    }

    /// 主站域名之外的页面都算「离开阅读」：creator.*、直播后台、外链。
    static func isOffsite(_ url: URL?) -> Bool {
        guard let host = url?.host?.lowercased(), !host.isEmpty else { return false }
        return host != "xiaohongshu.com" && host != "www.xiaohongshu.com"
    }

    deinit {
        windowObservers.forEach(NotificationCenter.default.removeObserver)
        observations.forEach { $0.invalidate() }
        memoryPressureSource?.cancel()
    }

    // MARK: - 生命周期

    override func loadView() {
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 1200, height: 840))
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.xhsChrome.cgColor
        view = container

        webView = makeWebView()
        webView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(webView)

        progressView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(progressView)

        webTopConstraint = webView.topAnchor.constraint(equalTo: container.topAnchor)
        progressTopConstraint = progressView.topAnchor.constraint(equalTo: container.topAnchor)

        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            // 顶部内缩量在 updateTopInsets() 里按标题栏实际高度动态计算，
            // 保证网页内容永远从红绿灯下方开始、全屏时自动归零。
            webTopConstraint,
            webView.bottomAnchor.constraint(equalTo: container.bottomAnchor),

            progressView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            progressView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            progressTopConstraint,
            progressView.heightAnchor.constraint(equalToConstant: 3),
        ])

        setupObservations()
        setupMemoryPressureMonitor()
    }

    override func viewDidLayout() {
        super.viewDidLayout()
        updateTopInsets()
    }

    /// fullSizeContentView 让窗口底色铺到标题栏，网页则要退到红绿灯下方。
    private func updateTopInsets() {
        guard let window = view.window else { return }
        let inset = max(0, view.bounds.height - window.contentLayoutRect.height)
        guard abs(webTopConstraint.constant - inset) > 0.5 else { return }
        webTopConstraint.constant = inset
        progressTopConstraint.constant = inset
    }

    override func viewDidAppear() {
        super.viewDidAppear()
        registerWindowObserversIfNeeded()
        // 窗口挂载之后才知道 view.window，标题栏配色要在这里再套一次
        applyReadingSettings(SettingsModel.shared.settings)
    }

    /// 由窗口控制器在窗口建好后调用，触发首页加载。
    func loadHomeIfNeeded() {
        guard !hasLoadedHome else { return }
        hasLoadedHome = true
        load(Self.homeURL)
    }

    // MARK: - WebView 构建

    /// 统一下发注入脚本。
    ///
    /// 首屏预着色（主题底色 + 隐藏顶部频道条）放在 documentStart，
    /// HTML 一解析出来就是对的颜色，不会先白一下再变黑；
    /// 其余脚本走 documentEnd，页面结构就绪后再动手。
    /// 设置变了就重装一次，下一次导航立即生效，无需额外重载。
    private func installUserScripts(_ controller: WKUserContentController,
                                    settings: ReadingSettings) {
        controller.removeAllUserScripts()

        let preTheme = ReaderStyle.preThemeScript(settings)
        if !preTheme.isEmpty {
            controller.addUserScript(WKUserScript(
                source: preTheme,
                injectionTime: .atDocumentStart,
                forMainFrameOnly: true
            ))
        }
        controller.addUserScript(WKUserScript(
            source: WebScripts.bootstrap,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: false
        ))
        controller.addUserScript(WKUserScript(
            source: ReaderStyle.runtimeScript,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        ))
        controller.addUserScript(WKUserScript(
            source: WebScripts.badgeScript,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        ))
    }

    private func makeWebView() -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        // 只限制「带声音」的媒体自动播放：信息流里视频卡片仍可静音自动预览，
        // 但不会突然出声，也避免多条视频同时解码占内存。
        configuration.mediaTypesRequiringUserActionForPlayback = .audio

        // 移动标识下必须同时切到移动视口，否则页面仍按桌面宽度排版
        if SettingsModel.shared.settings.deviceMode != "mac" {
            configuration.defaultWebpagePreferences.preferredContentMode = .mobile
        }

        // 未读角标脚本要往原生侧回传数字，必须先把消息处理器挂上，
        // 否则 postMessage 会直接抛异常，角标永远不更新。
        configuration.userContentController.add(badgeHandler, name: "xhsBadge")

        installUserScripts(configuration.userContentController,
                           settings: SettingsModel.shared.settings)

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.customUserAgent = Self.userAgent(for: SettingsModel.shared.settings.deviceMode)
        webView.allowsBackForwardNavigationGestures = true
        webView.allowsMagnification = true
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.underPageBackgroundColor = .xhsChrome
        if #available(macOS 13.3, *) {
            webView.isInspectable = true
        }
        return webView
    }

    // MARK: - 观测

    private func setupObservations() {
        let progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            let value = webView.estimatedProgress
            DispatchQueue.main.async {
                self?.progressView.update(value)
            }
        }
        observations.append(progressObservation)
    }

    private func registerWindowObserversIfNeeded() {
        guard windowObservers.isEmpty, let window = view.window else { return }

        let center = NotificationCenter.default
        let minimize = center.addObserver(
            forName: NSWindow.didMiniaturizeNotification, object: window, queue: .main
        ) { [weak self] _ in
            self?.webView.evaluateJavaScript(WebScripts.pauseMedia, completionHandler: nil)
        }
        let restore = center.addObserver(
            forName: NSWindow.didDeminiaturizeNotification, object: window, queue: .main
        ) { [weak self] _ in
            self?.webView.evaluateJavaScript(WebScripts.pauseMedia, completionHandler: nil)
        }
        windowObservers = [minimize, restore]
    }

    // MARK: - 内存

    private func setupMemoryPressureMonitor() {
        let source = DispatchSource.makeMemoryPressureSource(
            eventMask: [.warning, .critical],
            queue: .main
        )
        source.setEventHandler { [weak self] in
            self?.releaseMemory()
        }
        source.resume()
        memoryPressureSource = source
    }

    private func releaseMemory() {
        URLCache.shared.removeAllCachedResponses()
        let types: Set<String> = [WKWebsiteDataTypeMemoryCache, WKWebsiteDataTypeDiskCache]
        WKWebsiteDataStore.default().removeData(ofTypes: types, modifiedSince: .distantPast) {}
        webView.evaluateJavaScript(WebScripts.pauseMedia, completionHandler: nil)
    }

    // MARK: - 导航

    func load(_ url: URL) {
        webView.load(URLRequest(url: url))
    }

    @objc func reloadPage(_ sender: Any?) {
        if webView.url == nil {
            load(Self.homeURL)
        } else {
            webView.reload()
        }
    }

    @objc func forceReloadPage(_ sender: Any?) {
        webView.reloadFromOrigin()
    }

    @objc func goBack(_ sender: Any?) {
        guard webView.canGoBack else { return }
        webView.goBack()
    }

    @objc func goForward(_ sender: Any?) {
        guard webView.canGoForward else { return }
        webView.goForward()
    }

    @objc func goHome(_ sender: Any?) {
        load(Self.homeURL)
    }

    @objc func scrollToTop(_ sender: Any?) {
        webView.evaluateJavaScript(
            "window.scrollTo({ top: 0, behavior: 'smooth' });",
            completionHandler: nil
        )
    }

    @objc func openInBrowser(_ sender: Any?) {
        let url = webView.url ?? Self.homeURL
        NSWorkspace.shared.open(url)
    }

    // MARK: - 缩放

    @objc func zoomIn(_ sender: Any?) {
        setZoom(webView.pageZoom + Self.zoomStep)
    }

    @objc func zoomOut(_ sender: Any?) {
        setZoom(webView.pageZoom - Self.zoomStep)
    }

    @objc func resetZoom(_ sender: Any?) {
        setZoom(1.0)
    }

    private func setZoom(_ value: CGFloat) {
        let clamped = min(max(value, Self.minZoom), Self.maxZoom)
        webView.pageZoom = clamped
        SettingsModel.shared.settings.fontScale = Double(clamped)
    }

    private var savedZoom: CGFloat {
        let stored = CGFloat(SettingsModel.shared.settings.fontScale)
        guard stored > 0 else { return 1.0 }
        return min(max(stored, Self.minZoom), Self.maxZoom)
    }

    // MARK: - 阅读外观

    /// 把当前设置推送到页面。主题/字体只切 class，不重载、不重排。
    /// 把窗口底色 / 外观对齐到阅读主题。
    /// 首次调用时窗口可能还没挂上，等到有 window 再补，最多重试 12 次。
    private func applyThemeToWindow(_ theme: ReadingTheme, attempt: Int = 0) {
        guard attempt < 12 else { return }
        guard let window = view.window else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
                self?.applyThemeToWindow(theme, attempt: attempt + 1)
            }
            return
        }

        let tint: NSColor
        if theme.isDark, let custom = NSColor(hex: theme.background) {
            window.appearance = NSAppearance(named: .darkAqua)
            tint = custom
        } else {
            window.appearance = NSAppearance(named: .aqua)
            tint = .xhsChrome
        }

        window.backgroundColor = tint
        view.layer?.backgroundColor = tint.cgColor
        webView.underPageBackgroundColor = tint
    }

    func applyReadingSettings(_ settings: ReadingSettings) {
        guard isViewLoaded else { return }

        // 预着色脚本带着当前主题色，设置一变就重装，下一次导航即可无闪切换
        installUserScripts(webView.configuration.userContentController, settings: settings)

        // 标题栏那 52pt 是原生窗口底色，不跟着网页主题走的话，
        // 深色主题下会留一条刺眼的白边。这里让它跟随主题。
        applyThemeToWindow(ReadingThemes.theme(id: settings.theme))

        // 设备标识变化需要换 UA 并重载，站点才会返回另一种布局。
        let ua = Self.userAgent(for: settings.deviceMode)
        if webView.customUserAgent != ua {
            webView.customUserAgent = ua
            webView.reload()
            return
        }

        let zoom = CGFloat(settings.fontScale)
        if abs(webView.pageZoom - zoom) > 0.01 {
            webView.pageZoom = zoom
        }

        let json = ReaderStyle.settingsJSON(settings)
        webView.evaluateJavaScript(
            "window.__xhsReader && window.__xhsReader.apply(\(json));",
            completionHandler: nil
        )
    }

    static func userAgent(for mode: String) -> String {
        switch mode {
        case "ipad": return WebScripts.iPadUserAgent
        case "iphone": return WebScripts.iPhoneUserAgent
        default: return WebScripts.macUserAgent
        }
    }

    /// 切换侧栏，供菜单与快捷键调用。
    /// 从创作者中心回到阅读页：优先退回浏览器历史里的上一个主站页面，
    /// 这样滚动位置和之前的阅读上下文都还在；没有历史就回到发现页。
    @objc func goBackToReading() {
        // 已经在主站信息流/笔记页时，这个按钮等价于「回到顶部」，
        // 不做无意义的 goBack（否则会退到上一个笔记，看起来像坏了）。
        if let url = webView.url, !Self.isOffsite(url) {
            let path = url.path
            webView.evaluateJavaScript(
                "window.scrollTo({top:0,behavior:'smooth'});1", completionHandler: nil)
            if path.isEmpty || path == "/" || path == "/explore" { return }
        }
        if let back = webView.backForwardList.backItem,
           let host = back.url.host,
           !host.lowercased().hasPrefix("creator.") {
            webView.goBack()
            return
        }
        let target = lastReadingURL ?? URL(string: "https://www.xiaohongshu.com/explore")!
        let host = (target.host ?? "").lowercased()
        if host.hasPrefix("creator.") {
            webView.load(URLRequest(url: URL(string: "https://www.xiaohongshu.com/explore")!))
        } else {
            webView.load(URLRequest(url: target))
        }
    }

    @objc func toggleSidebar() {
        var settings = SettingsModel.shared.settings
        settings.hideSidebar.toggle()
        SettingsModel.shared.settings = settings
    }

}

// MARK: - NSUserInterfaceValidations

extension WebViewController: NSUserInterfaceValidations {

    func validateUserInterfaceItem(_ item: NSValidatedUserInterfaceItem) -> Bool {
        switch item.action {
        case #selector(goBack(_:)):
            return webView.canGoBack
        case #selector(goForward(_:)):
            return webView.canGoForward
        default:
            return true
        }
    }
}

// MARK: - WKNavigationDelegate

extension WebViewController: WKNavigationDelegate {

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        progressView.begin()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        progressView.finish()
        if let url = webView.url, let host = url.host, Self.isXHSHost(host),
           !host.lowercased().hasPrefix("creator.") {
            lastReadingURL = url
        }
        onCreatorStateChange?(isCreatorPage)
        applyReadingSettings(SettingsModel.shared.settings)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        progressView.finish()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        progressView.finish()
    }

    /// WebContent 进程被系统回收（内存压力）时自动重载，避免白屏。
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        progressView.finish()
        webView.reload()
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        let scheme = (url.scheme ?? "").lowercased()

        switch scheme {
        case "http", "https":
            // 用户主动点击的外链交给系统默认浏览器，站点内部的跳转留在应用内。
            if navigationAction.navigationType == .linkActivated,
               let host = url.host,
               !Self.isXHSHost(host) {
                NSWorkspace.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            if let host = url.host, Self.isXHSHost(host),
               !host.lowercased().hasPrefix("creator.") {
                lastReadingURL = url
            }
            decisionHandler(.allow)

        case "about", "blob", "data", "file", "javascript":
            decisionHandler(.allow)

        case "xhsapp":
            // 站内注入的「阅读设置…」用这个 scheme 把请求交回原生侧。
            if url.host == "settings" {
                (NSApp.delegate as? AppDelegate)?.openSettings(nil)
            }
            decisionHandler(.cancel)

        default:
            // xhsdiscover:// 等自定义 scheme：交给系统，失败则静默忽略。
            NSWorkspace.shared.open(url)
            decisionHandler(.cancel)
        }
    }

    static func isXHSHost(_ host: String) -> Bool {
        let lower = host.lowercased()
        return lower == "xiaohongshu.com"
            || lower.hasSuffix(".xiaohongshu.com")
            || lower == "xhs.cn"
            || lower.hasSuffix(".xhs.cn")
    }
}

// MARK: - WKUIDelegate

extension WebViewController: WKUIDelegate {

    /// target="_blank" 的链接：站内就地打开，站外交给系统浏览器，不新建窗口。
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        guard let url = navigationAction.request.url else { return nil }

        if let host = url.host, !Self.isXHSHost(host),
           ["http", "https"].contains((url.scheme ?? "").lowercased()) {
            NSWorkspace.shared.open(url)
        } else {
            webView.load(URLRequest(url: url))
        }
        return nil
    }
}
