//
//  SettingsView.swift
//  外观与阅读设置面板（SwiftUI）。
//

import SwiftUI

struct SettingsView: View {

    @ObservedObject var model: SettingsModel

    var body: some View {
        VStack(spacing: 0) {
            TabView {
                ThemeTab(model: model)
                    .tabItem { Label("外观", systemImage: "paintpalette") }

                TypographyTab(model: model)
                    .tabItem { Label("字体与布局", systemImage: "textformat.size") }

                CustomTab(model: model)
                    .tabItem { Label("自定义", systemImage: "curlybraces") }
            }

            Divider()

            HStack {
                Text("所有修改即时生效，不会重新加载页面")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("恢复默认") {
                    model.settings = .default
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
        .frame(width: 640, height: 620)
    }
}

// MARK: - 外观

private struct ThemeTab: View {

    @ObservedObject var model: SettingsModel

    private let columns = [GridItem(.adaptive(minimum: 104), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("设备模式")
                    .font(.headline)

                Picker("", selection: $model.settings.deviceMode) {
                    Text("桌面").tag("mac")
                    Text("iPad").tag("ipad")
                    Text("iPhone").tag("iphone")
                }
                .pickerStyle(.segmented)
                .labelsHidden()

                Text("移动端标识以手机版排版访问站点，部分页面入口与桌面版不同；切换后会自动重新加载。")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Divider()

                Text("阅读主题")
                    .font(.headline)

                Text("切换即时生效，不刷新页面。品牌标识始终保留原色。")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(ReadingThemes.all) { theme in
                        ThemeCard(theme: theme, selected: model.settings.theme == theme.id)
                            .onTapGesture {
                                model.settings.theme = theme.id
                            }
                    }
                }

                Divider().padding(.vertical, 4)

                Toggle("收起左侧导航栏", isOn: $model.settings.hideSidebar)
                Toggle("隐藏滚动条", isOn: $model.settings.hideScrollbar)
                Toggle("减少动效", isOn: $model.settings.reduceMotion)

                Spacer(minLength: 8)
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct ThemeCard: View {

    let theme: ReadingTheme
    let selected: Bool

    private var background: Color {
        theme.id == "original" ? Color(nsColor: .textBackgroundColor) : Color(hex: theme.background)
    }

    private var primary: Color {
        theme.id == "original" ? Color(nsColor: .labelColor) : Color(hex: theme.textPrimary)
    }

    private var secondary: Color {
        theme.id == "original" ? Color(nsColor: .secondaryLabelColor) : Color(hex: theme.textSecondary)
    }

    var body: some View {
        VStack(spacing: 7) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(background)

                VStack(alignment: .leading, spacing: 5) {
                    Capsule().fill(primary).frame(width: 40, height: 5)
                    Capsule().fill(secondary).frame(width: 56, height: 4)
                    // 第三条用该主题的强调色，选主题时一眼能看出差别
                    Capsule().fill(Color(hex: theme.accent)).frame(width: 30, height: 4)
                }
                .padding(.leading, 12)

                // 强调色 + 品牌红：左边是这套主题的强调色，右边是 logo 红，
                // 一眼同时看到"主题是什么味道"和"红标还在不在"。
                VStack {
                    Spacer()
                    HStack(spacing: 4) {
                        Spacer()
                        Circle()
                            .fill(Color(hex: theme.accent))
                            .frame(width: 9, height: 9)
                        Circle()
                            .fill(Color(hex: "#FF2442"))
                            .frame(width: 9, height: 9)
                    }
                    .padding(8)
                }
            }
            .frame(height: 56)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(selected ? Color.accentColor : Color.primary.opacity(0.12),
                                  lineWidth: selected ? 2 : 1)
            )

            Text(theme.name)
                .font(.caption)
                .foregroundStyle(selected ? Color.accentColor : .secondary)
        }
        .contentShape(Rectangle())
        .onHover { inside in
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
    }
}

// MARK: - 字体与布局

private struct TypographyTab: View {

    @ObservedObject var model: SettingsModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                Section {
                    Picker("字体", selection: $model.settings.fontFamily) {
                        ForEach(FontOptions.all) { option in
                            Text(option.name).tag(option.css)
                        }
                    }
                    .pickerStyle(.menu)

                    HStack {
                        Text("内容缩放")
                        Slider(value: $model.settings.fontScale, in: 0.7...1.6, step: 0.05)
                        Text(String(format: "%.0f%%", model.settings.fontScale * 100))
                            .monospacedDigit()
                            .frame(width: 48, alignment: .trailing)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("文字").font(.headline)
                }

                // 预览
                VStack(alignment: .leading, spacing: 6) {
                    Text("小红书 · 笔记标题预览")
                        .font(.system(size: 15 * model.settings.fontScale))
                        .fontWeight(.semibold)
                    Text("这段话用来预览字体与缩放效果，实际阅读时会应用到正文。")
                        .font(.system(size: 12 * model.settings.fontScale))
                        .foregroundStyle(.secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.primary.opacity(0.08)))

                Divider()

                Section {
                    Toggle("内容随窗口自动适配列数", isOn: $model.settings.autoFit)
                    Text("列数由站点按窗口宽度自行计算，改窗口大小或收起侧栏后会重新排。")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack {
                        Text("内容最大宽度")
                        Slider(
                            value: Binding(
                                get: { Double(model.settings.maxWidth) },
                                set: { model.settings.maxWidth = Int($0) }
                            ),
                            in: 0...1800,
                            step: 20
                        )
                        Text(model.settings.maxWidth == 0 ? "不限" : "\(model.settings.maxWidth)")
                            .monospacedDigit()
                            .frame(width: 48, alignment: .trailing)
                            .foregroundStyle(.secondary)
                    }
                    Text("0 表示铺满窗口。设为 1000–1400 更接近阅读器的窄栏体验。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("布局").font(.headline)
                }

                Spacer(minLength: 8)
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - 自定义

private struct CustomTab: View {

    @ObservedObject var model: SettingsModel

    private let sample = """
    /* 自定义 CSS，追加在主题之后，优先级最高 */
    .note-item .title {
      letter-spacing: 0.2px;
    }

    /* 例：给页面加一点留白 */
    .feeds-container {
      padding-top: 8px;
    }
    """

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("自定义 CSS")
                    .font(.headline)
                Spacer()
                Button("插入示例") {
                    if model.settings.customCSS.isEmpty {
                        model.settings.customCSS = sample
                    } else {
                        model.settings.customCSS += "\n\n" + sample
                    }
                }
                Button("清空") {
                    model.settings.customCSS = ""
                }
            }

            Text("直接作用于页面，保存后立即生效。选择器可参考浏览器开发者工具。")
                .font(.caption)
                .foregroundStyle(.secondary)

            TextEditor(text: $model.settings.customCSS)
                .font(.system(.body, design: .monospaced))
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.primary.opacity(0.1)))
        }
        .padding(24)
    }
}

// MARK: - 颜色

extension Color {
    init(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { text.removeFirst() }
        var value: UInt64 = 0
        Scanner(string: text).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
