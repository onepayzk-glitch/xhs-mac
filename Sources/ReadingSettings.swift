//
//  ReadingSettings.swift
//  阅读外观设置的模型、主题定义与持久化。
//

import Foundation
import Combine

// MARK: - 主题

struct ReadingTheme: Identifiable, Hashable {
    let id: String
    let name: String
    let background: String
    let surface: String
    let textPrimary: String
    let textSecondary: String
    let border: String
    let isDark: Bool

    var accent: String { ReadingThemes.accent(for: id) }
}

enum ReadingThemes {

    /// 每套主题的强调色。深色主题光靠背景和文字区分不出来——
    /// 九个深色底彼此都是"深灰"，真正让人一眼认出 Monokai 还是 Nord 的，
    /// 是链接、选中态、标签、按钮上那一抹颜色。
    static let accentMap: [String: String] = [
        "original": "#FF2442",
        "github": "#4183C4",
        "night": "#6DC1E7",
        "pixyll": "#463F5C",
        "newsprint": "#065588",
        "gothic": "#990000",
        "whitey": "#428BCA",
        "solarized-dark": "#268BD2",
        "solarized-light": "#268BD2",
        "monokai": "#A6E22E",
        "cobalt": "#FFC600",
        "catppuccin-mocha": "#CBA6F7",
        "catppuccin-frappe": "#CA9EE6",
        "catppuccin-macchiato": "#C6A0F6",
        "catppuccin-latte": "#8839EF",
        "dracula": "#BD93F9",
        "nord": "#88C0D0",
        "rose-pine-moon": "#C4A7E7",
        "rose-pine-dawn": "#907AA9",
        "tokyo-night": "#7AA2F7",
        "gruvbox": "#FABD2F",
        "one-dark": "#61AFEF",
        "vue": "#41B883",
        "vue-dark": "#4FC08D",
    ]

    static func accent(for id: String) -> String {
        accentMap[id] ?? "#FF2442"
    }

    static let all: [ReadingTheme] = [
        // 原版：完全不动站点配色，只做布局精简
        ReadingTheme(id: "original", name: "原版", background: "", surface: "",
                     textPrimary: "", textSecondary: "", border: "", isDark: false),
        ReadingTheme(id: "github", name: "GitHub",
                     background: "#FAFAFA", surface: "#F8F8F8",
                     textPrimary: "#333333", textSecondary: "#777777",
                     border: "#DFE2E5", isDark: false),
        ReadingTheme(id: "night", name: "Night",
                     background: "#363B40", surface: "#2E3033",
                     textPrimary: "#B8BFC6", textSecondary: "#808A93",
                     border: "#4A5058", isDark: true),
        ReadingTheme(id: "pixyll", name: "Pixyll",
                     background: "#FFFFFF", surface: "#F8F8F8",
                     textPrimary: "#333333", textSecondary: "#7A7A7A",
                     border: "#E5E5E5", isDark: false),
        ReadingTheme(id: "newsprint", name: "Newsprint",
                     background: "#F3F2EE", surface: "#E8E7DF",
                     textPrimary: "#1F0909", textSecondary: "#6A6A6A",
                     border: "#DADADA", isDark: false),
        ReadingTheme(id: "gothic", name: "Gothic",
                     background: "#FCFCFC", surface: "#F3F3F3",
                     textPrimary: "#333333", textSecondary: "#6F6F6F",
                     border: "#E5E5E5", isDark: false),
        ReadingTheme(id: "whitey", name: "Whitey",
                     background: "#FEFEFE", surface: "#F5F5F5",
                     textPrimary: "#333333", textSecondary: "#6A6A6A",
                     border: "#E5E5E5", isDark: false),
        ReadingTheme(id: "solarized-dark", name: "Solarized 深",
                     background: "#002B36", surface: "#073642",
                     textPrimary: "#839496", textSecondary: "#586E75",
                     border: "#0F4A57", isDark: true),
        ReadingTheme(id: "solarized-light", name: "Solarized 浅",
                     background: "#FDF6E3", surface: "#EEE8D5",
                     textPrimary: "#657B83", textSecondary: "#93A1A1",
                     border: "#DDD6C1", isDark: false),
        ReadingTheme(id: "monokai", name: "Monokai",
                     background: "#272822", surface: "#1E1F1C",
                     textPrimary: "#F8F8F2", textSecondary: "#75715E",
                     border: "#49483E", isDark: true),
        ReadingTheme(id: "cobalt", name: "Cobalt",
                     background: "#193549", surface: "#152B3C",
                     textPrimary: "#E1EFFF", textSecondary: "#7E9BB0",
                     border: "#0E3A5C", isDark: true),
        ReadingTheme(id: "catppuccin-mocha", name: "Catppuccin Mocha",
                     background: "#1E1E2E", surface: "#313244",
                     textPrimary: "#CDD6F4", textSecondary: "#A6ADC8",
                     border: "#45475A", isDark: true),
        ReadingTheme(id: "catppuccin-frappe", name: "Catppuccin Frappé",
                     background: "#303446", surface: "#414559",
                     textPrimary: "#C6D0F5", textSecondary: "#A5ADCE",
                     border: "#51576D", isDark: true),
        ReadingTheme(id: "catppuccin-macchiato", name: "Catppuccin Macchiato",
                     background: "#24273A", surface: "#363A4F",
                     textPrimary: "#CAD3F5", textSecondary: "#A5ADCB",
                     border: "#494D64", isDark: true),
        ReadingTheme(id: "catppuccin-latte", name: "Catppuccin Latte",
                     background: "#EFF1F5", surface: "#E6E9EF",
                     textPrimary: "#4C4F69", textSecondary: "#6C6F85",
                     border: "#DCE0E8", isDark: false),
        ReadingTheme(id: "dracula", name: "Dracula",
                     background: "#282A36", surface: "#21222C",
                     textPrimary: "#F8F8F2", textSecondary: "#6272A4",
                     border: "#44475A", isDark: true),
        ReadingTheme(id: "nord", name: "Nord",
                     background: "#2E3440", surface: "#3B4252",
                     textPrimary: "#ECEFF4", textSecondary: "#D8DEE9",
                     border: "#434C5E", isDark: true),
        ReadingTheme(id: "rose-pine-moon", name: "Rosé Pine Moon",
                     background: "#232136", surface: "#2A273F",
                     textPrimary: "#E0DEF4", textSecondary: "#908CAA",
                     border: "#393552", isDark: true),
        ReadingTheme(id: "rose-pine-dawn", name: "Rosé Pine Dawn",
                     background: "#FAF4ED", surface: "#FFF9F3",
                     textPrimary: "#575279", textSecondary: "#797593",
                     border: "#F2E9E1", isDark: false),
        ReadingTheme(id: "tokyo-night", name: "Tokyo Night",
                     background: "#1A1B26", surface: "#16161E",
                     textPrimary: "#A9B1D6", textSecondary: "#565F89",
                     border: "#292E42", isDark: true),
        ReadingTheme(id: "gruvbox", name: "Gruvbox",
                     background: "#282828", surface: "#3C3836",
                     textPrimary: "#EBDBB2", textSecondary: "#A89984",
                     border: "#504945", isDark: true),
        ReadingTheme(id: "one-dark", name: "One Dark",
                     background: "#282C34", surface: "#21252B",
                     textPrimary: "#ABB2BF", textSecondary: "#5C6370",
                     border: "#3E4451", isDark: true),
        ReadingTheme(id: "vue", name: "Vue",
                     background: "#FFFFFF", surface: "#F7F8FA",
                     textPrimary: "#34495E", textSecondary: "#7F8C8D",
                     border: "#EBEEF5", isDark: false),
        ReadingTheme(id: "vue-dark", name: "Vue Dark",
                     background: "#0F111A", surface: "#1A1D2B",
                     textPrimary: "#A6ACCD", textSecondary: "#717CB4",
                     border: "#23283D", isDark: true),
    ]

    static func theme(id: String) -> ReadingTheme {
        all.first { $0.id == id } ?? all[0]
    }

    /// 旧版本的主题 id（自定义九套）映射到新的 Typora 配色，
    /// 避免升级后设置里存着不存在的 id 导致回落到原版。
    static func migrate(_ id: String) -> String {
        let map: [String: String] = [
            "light": "github",
            "contrast": "github",
            "dark": "night",
            "midnight": "cobalt",
            "eyecare": "solarized-light",
            "solarized": "solarized-light",
            "paper": "newsprint",
            "sepia": "newsprint",
            "morandi": "pixyll",
            "pure-black": "gothic",
            "charcoal": "gruvbox",
            "drake": "dracula",
            "print": "newsprint",
            "one-dark": "one-dark",
        ]
        if all.contains(where: { $0.id == id }) { return id }
        return map[id] ?? "original"
    }
}

// MARK: - 字体选项

struct FontOption: Identifiable, Hashable {
    let id: String
    let name: String
    let css: String
}

enum FontOptions {
    static let all: [FontOption] = [
        FontOption(id: "system", name: "系统默认", css: ""),
        FontOption(id: "pingfang", name: "苹方", css: "-apple-system, 'PingFang SC', 'Helvetica Neue', sans-serif"),
        FontOption(id: "hiragino", name: "冬青黑体", css: "'Hiragino Sans GB', 'PingFang SC', sans-serif"),
        FontOption(id: "songti", name: "宋体", css: "'Songti SC', 'STSong', serif"),
        FontOption(id: "kaiti", name: "楷体", css: "'Kaiti SC', 'STKaiti', serif"),
        FontOption(id: "yuanti", name: "圆体", css: "'Yuanti SC', 'PingFang SC', sans-serif"),
        FontOption(id: "serif", name: "思源宋体", css: "'Source Han Serif SC', 'Noto Serif SC', 'Songti SC', serif"),
    ]
}

// MARK: - 设置模型

struct ReadingSettings: Codable, Equatable {

    /// 主题 id
    var theme: String = "original"
    /// 设备标识：mac / ipad / iphone，决定站点返回桌面版还是移动版
    var deviceMode: String = "mac"
    /// 字体族 CSS，空字符串表示系统默认
    var fontFamily: String = ""
    /// 内容缩放（WKWebView pageZoom）
    var fontScale: Double = 1.0
    /// 瀑布流列数随窗口宽度自适应
    var autoFit: Bool = true
    /// 内容最大宽度，0 表示不限制
    var maxWidth: Int = 0
    /// 收起左侧导航
    var hideSidebar: Bool = false
    /// 隐藏滚动条
    var hideScrollbar: Bool = false
    /// 减少动效
    var reduceMotion: Bool = false
    /// 用户自定义 CSS，优先级最高
    var customCSS: String = ""

    static let `default` = ReadingSettings()
}

// MARK: - 持久化

enum ReadingSettingsStore {

    private static let legacyKey = "reader.settings.v1"

    /// 设置落盘到 Application Support，用原子写，避免被强杀时丢掉最后一次修改。
    /// UserDefaults 的 set 是异步刷盘的，kill -9 会丢；这里改成写完即生效。
    private static var dir: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory,
                                            in: .userDomainMask).first!
        return base.appendingPathComponent("XHS-Mac", isDirectory: true)
    }

    private static var fileURL: URL { dir.appendingPathComponent("settings.json") }
    private static var backupURL: URL { dir.appendingPathComponent("settings.bak.json") }

    static func load() -> ReadingSettings {
        let fm = FileManager.default

        if let data = try? Data(contentsOf: fileURL),
           var decoded = try? JSONDecoder().decode(ReadingSettings.self, from: data) {
            let migrated = ReadingThemes.migrate(decoded.theme)
            if migrated != decoded.theme {
                decoded.theme = migrated
                save(decoded)
            }
            return decoded
        }

        // 主文件坏了就回退到上一版备份
        if let data = try? Data(contentsOf: backupURL),
           var decoded = try? JSONDecoder().decode(ReadingSettings.self, from: data) {
            decoded.theme = ReadingThemes.migrate(decoded.theme)
            try? data.write(to: fileURL, options: .atomic)
            return decoded
        }

        // 从旧的 UserDefaults 迁移一次
        if let data = UserDefaults.standard.data(forKey: legacyKey),
           let decoded = try? JSONDecoder().decode(ReadingSettings.self, from: data) {
            save(decoded)
            return decoded
        }

        return .default
    }

    static func save(_ settings: ReadingSettings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        let fm = FileManager.default

        if !fm.fileExists(atPath: dir.path) {
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }

        // 现有文件先转成备份，再原子覆盖主文件
        if let current = try? Data(contentsOf: fileURL), current != data {
            try? current.write(to: backupURL, options: .atomic)
        }
        try? data.write(to: fileURL, options: .atomic)
    }
}

// MARK: - 全局设置模型

final class SettingsModel: ObservableObject {

    static let shared = SettingsModel()

    @Published var settings: ReadingSettings {
        didSet {
            guard settings != oldValue else { return }
            ReadingSettingsStore.save(settings)
            onChange?(settings)
        }
    }

    /// 由 AppDelegate 绑定到当前 WebViewController。
    var onChange: ((ReadingSettings) -> Void)?

    init() {
        settings = ReadingSettingsStore.load()
    }
}
