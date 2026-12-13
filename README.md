# 小红书 Mac 客户端

一个给 macOS 用的小红书阅读器：原生窗口 + 系统 WebView，只有 1.2 MB，常驻内存 30 MB 左右。

> **非官方项目。** 与小红书官方无关，未获授权。只做个人阅读用的界面优化，不抓取、不分发任何平台内容。使用前请阅读 [免责声明](DISCLAIMER.md)。
>
> **Unofficial project.** Not affiliated with, or endorsed by, Xiaohongshu. Read the [Disclaimer](DISCLAIMER.md).

[English](README.en.md) · 中文

---

## 为什么做这个

网页版小红书在 Mac 上能用，但不好读：瀑布流按固定列宽排、侧栏占掉一大块、字体不能改、夜里看刺眼。装个浏览器扩展只能改一部分，Electron 套壳又要吃掉几百兆内存。

这个项目走另一条路：**直接用系统自带的 WKWebView 装网页，然后只改样式**。没有 Node、没有 Chromium、没有中间层，包体 1.2 MB，主进程 28–30 MB。

## 截图

![深色主题下的首页](docs/home-dark.png)

![六套主题对照](docs/themes.png)

## 功能

**阅读**

- 列数跟随窗口宽度（1200px 窗口收起侧栏后是五列），改窗口大小时站点自己重排
- 侧栏收窄到刚好放下图标和文字，可一键收起（`⌘\`）
- 字体族与字号可调，正文、标题、次要文字分层缩放
- 内容区最大宽度可限制，宽屏上不长成一条越过整个屏幕的横线
- 多图笔记在图片区左右常显翻页按钮（站点自带那对只有悬停才出现、还几乎透明），当前第几张右下角直接可读

**主题**

- 24 套配色，全部取自公开主题文件，不是自己配的（见下方「主题来源」）
- 每套主题带独立强调色，链接、当前频道、选中 tab、按钮、话题标签都跟着走
- 深色主题下整套界面重绘：按元素**实际算出的颜色**改写，不是枚举类名
- 彩色元素保留色相只压亮度，不会把粉色标签压成灰
- 品牌红全程保护：图片、视频、画布、logo 元素一律不碰
- 留了自定义 CSS 输入框，想改什么直接写

**其他**

- 创作者中心有「返回阅读」按钮（`⌘[`），这是原站没有的
- 「更多」弹层里多一条「阅读设置…」，直达外观面板
- 通知页、消息页与首页对齐，不再被双重缩进推到屏幕中间
- 支持 `open -a 小红书 <url>` 直接跳任意页面

「更多」弹层里多出来的第一条，就是通往设置的入口：

![更多弹层中的阅读设置入口](docs/more-menu.png)

## 下载

不想碰命令行的话，直接下打包好的：

**[下载 1.0.9（通用二进制，Apple Silicon + Intel）](https://github.com/onepayzk-glitch/xhs-mac/releases/latest)**

解压后把「小红书.app」拖进「应用程序」。作者没有 Apple 开发者证书，只做了本地签名，所以第一次打开要**右键 →「打开」**；要是还提示"已损坏"，执行一次 `xattr -cr /Applications/小红书.app`。

## 安装

### 一键安装

```bash
git clone https://github.com/onepayzk-glitch/xhs-mac.git
cd xhs-mac
./install.sh
```

或者不克隆，直接跑：

```bash
curl -fsSL https://raw.githubusercontent.com/onepayzk-glitch/xhs-mac/main/install.sh | bash
```

脚本会检查系统版本与编译工具链、编译、安装到 `~/Applications`、清掉隔离属性并启动。全程约 20–40 秒。

**要求**：macOS 13 Ventura 或更新；Xcode 命令行工具（`xcode-select --install`）。装完是 ad-hoc 签名，首次打开若提示「无法验证开发者」，右键 →「打开」一次即可。

### 手动构建

```bash
./build.sh                 # 通用二进制（arm64 + x86_64）
./build.sh --arm64-only    # 只编本机架构，快一倍
open build/小红书.app
```

## 使用

| 操作 | 快捷键 |
| --- | --- |
| 外观与阅读设置 | `⌘,` |
| 收起 / 展开侧栏 | `⌘\` |
| 从创作者中心返回 | `⌘[` |
| 放大 / 缩小 / 实际大小 | `⌘+` `⌘-` `⌘0` |
| 回到顶部 | `⌘↑` |
| 图片上一张 / 下一张 | `←` `→` |
| 返回 / 前进 | 双指左右滑 |
| 缩放 | 捏合 |

设置存在 `~/Library/Application Support/XHS-Mac/settings.json`，写入是原子的（先写备份再替换），强杀进程也不会丢。

卸载：`./uninstall.sh`，加 `--purge` 连设置一起删。

## 主题来源

配色不是自己调的，色值全部来自各家公开的主题文件：

| 来源 | 主题 |
| --- | --- |
| Typora 官方仓库 `typora-default-themes` | GitHub、Night、Pixyll、Newsprint、Gothic、Whitey |
| Catppuccin 官方 Obsidian 主题 | Mocha、Macchiato、Frappé、Latte |
| Dracula 官方 Obsidian 主题 | Dracula |
| Nord 官方 Obsidian 主题 | Nord |
| Rosé Pine 官方 | Moon、Dawn |
| Tokyo Night（VS Code 主题） | Tokyo Night |
| Gruvbox 官方 Vim 配色 | Gruvbox |
| 长期固定的标准色板 | Solarized 深 / 浅、Monokai、Cobalt、One Dark、Vue 深 / 浅 |

每套取六个值：背景、卡片面、正文、次要文字、边框、强调色。改主题只需要动 `Sources/ReadingSettings.swift` 里的一个数组。

## 怎么实现的

一句话：**不改网站，只改它的样式表**。

- `Sources/WebViewController.swift` — WKWebView 承载、导航策略、外链处理、内存压力回收
- `Sources/ReaderStyle.swift` — 注入的 CSS 与运行时脚本（布局、主题变量、深色重绘）
- `Sources/ReadingSettings.swift` — 主题定义、设置持久化
- `Sources/SettingsView.swift` — SwiftUI 设置面板，经 `NSHostingView` 挂进 AppKit
- `Sources/MainWindowController.swift` — 窗口、标题栏按钮

**为什么不重排成六列**：试过用 CSS 多列把卡片挤成 5–6 列，视觉上更好看，但站点的信息流是虚拟列表——它用自己那套绝对坐标判断"是否滚到底"，重排后两边坐标对不上，它会一直以为还没到底，于是**永远不再加载下一页**（实测滚到底也只停在 30 条）。所以布局交还给站点，本项目只改颜色、字体、留白与侧栏宽度。

深色主题的难点不是配色表，是**站点把颜色写死在组件样式里**。只靠类选择器永远补不全，所以改成运行时遍历元素、读 `getComputedStyle` 得到的真实颜色，再决定改写什么：

- 浅色背景 → 大面积压到页面底色、小块压到卡片层
- 彩色背景 → 保留色相，只降亮度
- 深色文字 → 提亮，彩色文字保留色相
- 浅色边框、深色 SVG → 各自归位

触发时机四个：应用设置时全量扫 + 3 次补扫（懒加载是陆续出现的）、`MutationObserver` 增量、8 秒空闲巡检、换页重扫。细节见 [DEVELOPMENT.md](DEVELOPMENT.md)。

## 已知限制

- 只在 macOS 上跑，没有 Windows / Linux 计划
- 平台改版可能让样式失效，作者不保证持续维护
- 通知页内容区固定 730px，右侧留白是刻意的（通知条目横向太长不好读）
- 深色重绘在首页约 5000 节点、单次 60–120 ms，只在切主题和换页时发生；滚动瀑布流若掉帧，可调低巡检频率
- 不做下载、不做离线、不做多账号

## 许可

代码 MIT。**不涉及**任何第三方商标、标识、内容或服务，详见 [LICENSE](LICENSE) 与 [DISCLAIMER.md](DISCLAIMER.md)。
