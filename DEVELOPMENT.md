# 小红书 Mac 客户端

一个原生 macOS 小红书客户端。**Swift + WKWebView**，不是 Electron，也不是 Tauri。

- 安装包 **1.2 MB**
- 主进程内存 **约 30 MB**
- 冷启动 **不到 1 秒**

---

## 为什么不用 GitHub 上那套方案

网上主流的「网页转桌面应用」方案有两条路：

| 方案 | 代表项目 | 包体 | 空载内存 | 滚动/手势手感 |
|---|---|---|---|---|
| Electron | 各种 `xxx-desktop` | 80–150 MB | 250–400 MB | 中（Chromium 合成层） |
| Tauri | [Pake](https://github.com/tw93/Pake)、[PakePlus](https://github.com/Sjj1024/PakePlus) | 5–10 MB | 80–150 MB | 好（系统 WebView） |
| **本项目** | 原生 Swift + WKWebView | **1.1 MB** | **30 MB** | **原生** |

Tauri 已经用系统 WebView 了，思路是对的。但为了跨 Windows/Linux，它中间隔了 Rust 运行时、TAO 窗口层和 WRY 抽象层——这些在 macOS 上全是额外开销。

既然只做 Mac，就直接调 Apple 自己的 API：`WKWebView` 承载页面，`AppKit` 管窗口，`SwiftUI` 做设置面板。少一层抽象，启动更快、内存更低，而且拿到的全是原生能力：

- 触控板双指左/右滑 = 前进/后退（系统级手势，不是模拟的）
- 滚动橡皮筋、惯性、动量滚动与原生长文一致
- 双指捏合缩放、⌘+/⌘-/⌘0 缩放
- 原生右键菜单（拷贝链接、在新窗口打开、检查元素）
- 原生全屏、原生窗口贴边、原生深浅色

## 阅读功能

按 `⌘,` 打开「外观与阅读设置」。

### 1. 内容自动适配屏幕

小红书的网页版用 JS 算好绝对坐标来排瀑布流（`note-item` 是 `position:absolute`），窗口拉宽只会让卡片变胖，列数写死 4 列。

这里的做法是先解除绝对定位、再用 CSS 多列重排，列数按 `容器宽度 ÷ 220` 动态计算：侧栏展开约 4 列，收起后 5 列，宽屏继续增加，2–8 列之间自动取值。窗口缩放时实时重算。

设置里可关闭，关掉就交还官方布局。

### 2. 侧栏可收起

`⌘\` 一键收起左侧导航。收起后不只是隐藏，还会把内容区预留的左内边距一并归零，内容真正铺满整屏——这一步是运行时逐层探测祖先元素的 `padding-left` / `margin-left` 做的，因为小红书的侧栏是 `position:fixed`，光隐藏它内容不会自己左移。

### 3. 字体自定义

- **字体族**：系统默认 / 苹方 / 冬青黑体 / 宋体 / 楷体 / 圆体 / 思源宋体
- **内容缩放**：70%–160%，作用于整页
- 设置面板带实时预览

### 4. 阅读主题

九套主题，全部实测过列表页与导航区：

| 主题 | 底色 | 适用场景 |
|---|---|---|
| 原版 | 官方配色 | 默认，完全不干预 |
| 云白 | `#FFFFFF` | 亮环境、想要纯净白 |
| 墨夜 | `#121212` | 夜间，对比柔和不刺眼 |
| 纯黑 | `#000000` | OLED 屏、极暗环境 |
| 护眼绿 | `#C7EDCC` | 长时间浏览 |
| 暖纸 | `#F5EFE6` | 类纸质书 |
| 羊皮纸 | `#EFE3C8` | 复古、暖黄 |
| 莫兰迪 | `#E9E7E2` | 低饱和、克制的灰调 |
| 高对比 | `#FFFFFF` + 纯黑字 | 视力不佳或强光下 |

设计上有两条硬约束：

- **品牌 logo 永远保持原色**。没有用 `filter: invert()` 那类整体反色 hack——那会把红色 logo 变成青色。主题只改背景、卡片、文字、边框、图标，`img` / `video` / `[class*="logo"]` 全部显式排除，红色 logo 在任何主题下都是页面最醒目的元素。
- **主题切换零重排**。所有主题规则一次性注入成静态样式表，切换只是给 `<html>` 换个 class，不重载页面、不重建 DOM、不增加内存。

### 5. 设备标识（移动端能力）

**顶部**：官方 header 72px，下面还有一条 72px 的频道关键词条（推荐/穿搭/美食…），一屏近 150px 全是横幅。现在 header 压到 52px，搜索框收到 32px 高、留白同步收紧，频道条整条去掉——顶部总占用从 144px 降到 68px。

**侧栏**：官方固定 223px，导航项右边挂着一大截空白。现在收缩到 116px（按最长的「关于我们」定），左右内边距各 14px，胶囊等宽，内容紧接着左移——卡片区从 916px 变宽到 1006px，同一屏 4 列但每张更宽。底部 ICP 备案块在窄栏里没有阅读价值，已隐藏。

**入口**：标题栏右上角两个按钮（☰ 侧栏 / ⚙ 外观），或菜单 `小红书 → 外观与阅读设置…`，快捷键 `⌘,`。

`⌘,` → 外观 → 设备模式，三档可切：**桌面 / iPad / iPhone**。

切换后换 UA 并重新加载，站点按对应终端返回页面。实测结论先说清楚：

- 桌面标识拿到的是完整 PC 版，功能全、排版是 4 列瀑布流
- iPad / iPhone 标识拿到的确实是**移动版页面**（单栏大图），但小红书现在的移动端 H5 已大幅收敛，未登录状态只给一张「小红书 App 你的生活指南」引导页，底部 tab 栏（首页/购物/+/消息/我）不出现，消息中心不对外提供。站点是靠产品策略收紧的，不是靠 UA 检测，所以改标识也绕不过去
- 也就是说：**想要消息、私信这类能力，靠 fake 标识拿不到**

所以这部分我做了两件事：把设备模式保留成可选项（移动版排版对长文阅读其实挺友好），同时用下面这个真办法补上消息提醒。

### 6. Dock 未读角标

这是 Web 端真正给不了、而原生壳能做到的能力。

页面里每 5 秒扫一次左侧导航的未读红点（只统计尺寸小于 48px 的元素，避免把卡片角标算进去），把总数通过 `postMessage` 回传给原生，设置 `NSApp.dockTile.badgeLabel`。有新消息时 Dock 图标直接显示数字，超过 99 显示 `99+`，清零自动消失。

不碰任何私有接口，只读页面上已经渲染出来的角标，登录后自动生效。

### 7. 其他阅读器能力

- **内容最大宽度**：0–1800px，超宽屏下收成居中窄栏（Reeder 那一类做法）
- **隐藏滚动条**
- **减少动效**：关掉页面所有 animation / transition
- **回到顶部**：`⌘↑`，平滑滚动
- **自定义 CSS**：一个完整编辑器，追加在主题之后、优先级最高，可以覆盖任意选择器。面板里有「插入示例」和「清空」，底部有「恢复默认」

## 快捷键

| 快捷键 | 功能 |
|---|---|
| `⌘,` | 外观与阅读设置 |
| `⌘\` | 收起 / 展开侧栏 |
| `⌘R` / `⇧⌘R` | 刷新 / 强制刷新 |
| `⌘[` / `⌘]` | 后退 / 前进 |
| 双指左滑 / 右滑 | 后退 / 前进 |
| `⌘+` / `⌘-` / `⌘0` | 放大 / 缩小 / 实际大小 |
| `⌘↑` | 回到顶部 |
| `⇧⌘H` | 回到首页 |
| `⇧⌘O` | 在默认浏览器中打开当前页 |
| `⌃⌘F` | 全屏 |
| `⌘W` | 关闭窗口（进程保留） |

## 内存与流畅度

- 全程只有一个 `WKWebView` 实例，不预加载、不缓存多页
- 只限制「带声音」的媒体自动播放——视频卡片仍能静音预览，但不会十几条同时解码
- 接入系统内存压力源，收到 warning/critical 就清 URLCache 和 WebKit 缓存
- 窗口最小化时暂停页内所有音视频
- WebContent 进程被系统回收后自动重载，不白屏
- 主题切换不重载页面；新增功能对内存的增量约 2 MB

实测：默认状态未登录首页信息流，主进程 30 MB，渲染进程约 400 MB——后者是瀑布流图片解码的成本，Safari 打开同一页也是这个量级。

## 构建

环境要求：macOS 13+、Xcode 或 Command Line Tools。

```bash
./build.sh              # 通用二进制，输出 build/小红书.app
./build.sh --arm64-only # 只编 Apple Silicon，构建快一倍
```

重新生成图标（纯代码绘制，无需外部素材）：

```bash
swift Tools/make_icon.swift /tmp/xhsicon
iconutil -c icns /tmp/xhsicon/AppIcon.iconset -o Resources/AppIcon.icns
```

## 目录结构

```
XHS-Mac/
├── build.sh                       # 构建脚本（编译 → lipo → 签名）
├── Sources/
│   ├── main.swift                 # 入口
│   ├── AppDelegate.swift          # 生命周期、窗口唤起
│   ├── MainWindowController.swift # 窗口外观、状态持久化
│   ├── WebViewController.swift    # WKWebView：导航、缩放、内存、样式推送
│   ├── ReaderStyle.swift          # 注入的样式表与运行时脚本
│   ├── ReadingSettings.swift      # 设置模型、九套主题定义、持久化
│   ├── SettingsView.swift         # SwiftUI 设置面板
│   ├── SettingsWindowController.swift
│   ├── BadgeHandler.swift         # 未读红点 → Dock 角标
│   ├── ThinProgressView.swift     # 顶部细进度条
│   ├── MenuFactory.swift          # 原生菜单与快捷键
│   └── WebScripts.swift           # UA + 基础美化 CSS
├── Tools/make_icon.swift          # 图标生成器
└── Resources/
    ├── Info.plist
    └── AppIcon.icns
```

## 说明与限制

- 这是**第三方壳**，页面内容、账号体系全部来自小红书官方 Web 端，客户端只负责容器与阅读体验打磨。官方接口或前端结构变化时，壳本身一般不受影响。
- 未集成小红书私有 API，没有任何数据抓取或绕过登录的行为。
- **Dock 未读角标**是通过轮询页面已渲染的红点实现的，不依赖私有接口；**系统通知弹窗**没做，那需要接小红书推送通道，属于逆向范畴。
- 移动端标识（iPad / iPhone）实测只能拿到 App 引导页，消息中心不开放，别指望用它对标手机 App。
- 主题对列表页、顶部导航、频道栏、侧栏都做过实测；笔记详情页的阅读样式是按官方常见结构写的，未登录状态下详情页会返回 404、无法完整验证。登录后如果发现某处配色不理想，直接在「自定义」里补一条 CSS 即可，也可以反馈给我补进内置规则。
- 首次使用需在小红书网页扫码或手机号登录，之后 Cookie 持久保存。

## 界面精简（2026-12）

为了把纵向和横向空间都还给内容，做了几处结构级裁剪：

| 位置 | 处理前 | 处理后 |
| --- | --- | --- |
| 顶部 header | 72px + 频道条 72px = 144px | 52px，频道条整条移除，内容留位 68px |
| 搜索框 | 40px 高、上下各 16px 留白 | 32px 高，留白收紧 |
| 侧栏 | 223px，底部带备案/协议/关于我们 | 116px（`max-content` + `min-width`），只留 7 个导航项 |
| 右上角 | 创作中心、业务合作 | 已移除 |
| 左下角 | 更多、社区规范、隐私政策、关于我们、ICP 备案 | 已移除 |

侧栏收窄后内容区起点由 235px 提到 164px，卡片区宽 916→1006px。收窄的代价是必须保住文字标签：导航项本身只需要约 96px，116px 是留下 20px 余量的结果。

### 一个必须记住的坑：`.channel-list` 是重名类

顶部频道条和**侧栏导航列表**用的是同一个类名 `ul.channel-list`。早期为了隐藏频道条写了

```js
document.querySelectorAll('.channel-container, .channel-scroll-container, .channel-list')
```

结果侧栏导航整列被干掉，只剩下悬空图标——因为 `display:none` 打在了侧栏自己的 `ul` 上。现在只压前两层 `.channel-container` / `.channel-scroll-container`，实测足以去掉频道条。

同理，底部信息区不能靠文本选择器逐个删（删掉"关于我们"会在原位留下半截图标残影），正确做法是按结构清：找到 `.side-bar`，保留其中包含 `ul.channel-list` 的那个子树，其余兄弟节点一律 `display:none !important`。

### 诊断经验

要判断某个元素是否真的可见，只读 `getComputedStyle` 不够——被祖先 `display:none` 的元素自身仍是 `display:block / visibility:visible / opacity:1`，但 `getBoundingClientRect()` 全为 0。页面里同时存在多个 `.side-bar`（隐藏的那个 rect 为 0）时，先按 rect 过滤再取数据。

## 设置持久化（为什么曾经会丢）

最初设置存在 `UserDefaults`：

```swift
UserDefaults.standard.set(data, forKey: "reader.settings.v1")
```

`UserDefaults.set` 只写进内存缓存，落到 plist 由系统在之后某个时刻合并刷盘（通常几秒，且可能更久）。设置面板里改一项，UI 立刻变、内存里的 model 立刻变，但磁盘上还是旧值。此时进程被 `kill -9`，缓存直接丢弃——下次启动读到的就是上一次成功刷盘的值，或者干脆是默认值。

这种丢法很隐蔽：因为界面上看不出任何异常，改动在当次运行内一直有效，只有重启才暴露。

现在改成原子写文件：

```
~/Library/Application Support/XHS-Mac/settings.json     # 当前设置
~/Library/Application Support/XHS-Mac/settings.bak.json # 上一次的设置
```

`Data.write(options: .atomic)` 是写完临时文件再 `rename`，落盘即生效，不受进程被强杀影响。读取顺序：主文件 → 备份 → 旧 UserDefaults（迁移一次）→ 默认值。另外 `applicationWillTerminate` 会再落一次盘。

同一份配置文件也可以手工编辑，改完重启即可生效。

### 遗留

字体族与字体缩放这两项在数据丢失前没有留下任何痕迹，无法还原，需要重新设置一次。

## 主题：改用 Typora 的配色体系

原来那九套是随手配的，深色主题在非首页（消息、通知、创作者中心）会翻车：站点把颜色写死在组件样式里，枚举类名永远覆盖不全。现在整站换成 Typora 的配色，并加了一层运行时重绘。

**主题清单（18 套）**

| 来源 | 主题 |
| --- | --- |
| 站点原样 | 原版 |
| Typora 内置 | GitHub、Night、Monokai、Cobalt、Solarized 深、Solarized 浅、Pixyll、Newsprint |
| Typora 社区 | One Dark、Nord、Vue Dark、Gothic、Charcoal、Vue、Whitey、Drake、Print |

配色取自各主题公开的 CSS 变量（背景、正文、次要文字、边框、深浅标记）。所有主题都保留品牌红：`img / video / canvas / .header-logo / [class*="logo"]` 显式排除，设置卡片右下角也画了红点，一眼能看出品牌色没被吃掉。

旧主题 id 全部做了迁移映射（`dark → Night`、`midnight → Cobalt`、`eyecare → Solarized 浅`、`paper/sepia → Newsprint`、`morandi → Pixyll`、`light/contrast → GitHub`），升级后不会突然跳回原版。

## 深色兼容层：按"实际算出来的颜色"重绘

深色主题最大的坑不是配色表，而是**站点写死的颜色**。典型症状：通知页整片 `rgb(51,51,51)` 的字落在深色底上，肉眼几乎看不见；顶部 tab 条又是一块纯白。

只靠类选择器打不完这个地鼠，所以加了一层运行时重绘（`retint`）：

1. 遍历可见元素，读 `getComputedStyle` 得到**实际**背景色与文字色
2. 背景亮度 > 0.45（含半透明白、含白色的渐变）→ 重绘：面积 > 12 万 px² 的走 `data-xhs-tint-base`（页面底色），小块走 `data-xhs-tint-bg`（卡片层），并抹掉亮渐变
3. 直接承载文字且文字亮度 < 0.42（含本身近乎透明的文字）→ `data-xhs-tint-fg`
4. 浅色边框（亮度 > 0.45）→ `data-xhs-tint-border`
5. 深色 SVG 的 `fill` / `stroke`（亮度 < 0.45）→ `data-xhs-tint-fill`
6. 只在深色主题下生效，切回浅色会清空所有标记

阈值都不是拍脑袋：0.45 对应 `#999` 这一档，之前卡在 0.6，中灰色的底、浅灰的描边全在门外；文字 0.42 覆盖到 `#AAA`，再浅就是正常设计的高亮色了。大面积与小面积分两级，是为了不让所有白块都塌成同一个平面 —— 页面底、卡片、卡片内的块要能看出三层。

**三个触发时机**（缺一个就会漏）：

- 应用设置时全量扫一遍，并在 350 / 1200 / 2600ms 各补一次（懒渲染的区块是陆续出现的）
- `MutationObserver` 盯 `childList` + `class/style` 属性变化，600ms 合并一次，只处理新增子树（滚动加载时不整页重算）
- 8 秒一次的空闲巡检（`requestIdleCallback`），兜住前两者都漏掉的情况

节点用自定义字段 `__xhsTinted` 去重，重复巡检不会把数组撑爆，也不会反复触发重排。

**代价**：首页约 5000 个可见节点，一次全量扫描约 60–120ms，只发生在切主题或换页时；增量与巡检都跑在空闲时段。

## 顺带修掉的几处

- **通知/消息页内容被推到中间**：`.with-side-bar` 带 235px 缩进，`.notification-page` 又叠了一个 117px 的居中 `margin-left`，两者相加 353px。现在 `applySidebar` 的锚点从"只认 `.feeds-container`"扩展到 `.with-side-bar`，并额外把主内容容器的居中 margin 归零，内容起点从 353 拉回 164，与首页对齐。
- **吸顶条发白**：`.reds-sticky` 这类元素是"先存在、后变可见"，`MutationObserver` 抓不到出现时机，改为直接给 CSS 规则。
- **标题栏白边**：那 52pt 是原生窗口底色，不跟网页主题走。现在窗口 `appearance` 与 `backgroundColor` 一起跟随主题；首次调用时窗口可能还没挂上，用最多 12 次重试兜底。

## 创作者中心的返回入口

`creator.xiaohongshu.com` 是独立子域，站内没有回主站的按钮。点「发布」进去之后就只能在地址栏里改地址，或者关掉重开。

现在标题栏右侧多了一个返回箭头，**只在创作者中心出现**，另外 `⌘[` 和「显示 › 返回阅读」菜单也能用。

返回目标按这个顺序取：

1. 如果浏览器历史里的上一页是主站页面，直接 `goBack()` —— 滚动位置、之前看的那一页都还在
2. 否则回到进入创作者中心前记下的最后一个主站地址（在每次主站导航时更新）
3. 都没有就打开发现页

**这里踩了个布局坑值得记**：按钮挂在 `NSTitlebarAccessoryViewController` 右侧，容器宽度最初是让 `NSStackView` 自适应。结果按钮从 2 个变 3 个时，accessory 不会跟着变宽，`NSStackView` 从左往右排，**最左边那个被裁掉**——表现就是"代码明明写了，界面上没有"。

修法两条：容器宽度写死 96pt（三个 26pt 按钮 + 间距 + 内边距），stack 改为右对齐；按钮不用 `isHidden` 切换（会触发 stack 重排），改用 `alphaValue` + `isEnabled`，布局从头到尾不变。

状态同步走了两条路，都指向同一个 `setBackButtonVisible(_:)`：导航回调覆盖整页跳转，`observe(\.url)` 覆盖站内 `pushState`。只挂回调会漏掉前端路由，只挂 KVO 则在页面尚未完成首帧时拿到 nil。

## 「更多」弹层

老板反馈"字体堆在一起，设置也不在里面"，查下来两个独立原因：

**堆叠**：站点让这个弹层（`.information-pad`）的宽度跟着侧栏走。侧栏被我们压到 116px 之后，弹层也只剩 112px，而它里面有 11 个条目——每一条都折成两三行，看起来就是一坨字。修复是给弹层固定 212px 宽、与侧栏解耦，条目统一 34px 行高 + 单行省略 + 圆角 hover。

**设置入口**：站点自己的"设置"其实一直在里面（就是"深色模式/通知设置"那组），只是被挤没了。另外我们自己的外观面板确实不在。现在往弹层顶部注入一条「阅读设置…」，点击走 `xhsapp://settings` 自定义 scheme，由 `decidePolicyFor` 接住并打开原生面板——和 `⌘,` 是同一个入口。

注入时机跟着 `hideExtras()` 与 1.2 秒巡检走，用 `[data-xhs-reading]` 标记去重；弹层是点开才渲染的，所以不能只在页面加载时插一次。

## 主题：色值全部照抄，不自己配

上一版是我自己拼的配色，结果九套深色主题几乎分不出来——因为我自己造的色值本来就都是"深灰 + 浅灰 + 一个红"。这版改成直接从各家官方主题文件里取值。

**取值来源（都是抓的原始文件，不是凭印象）**

| 来源 | 主题 | 取自 |
| --- | --- | --- |
| Typora 官方仓库 `typora/typora-default-themes` | GitHub、Night、Pixyll、Newsprint、Gothic、Whitey | 各 `themes/*.css` 里的 `--bg-color` / `--text-color` / 链接色 |
| Catppuccin 官方 Obsidian 主题 | Mocha、Macchiato、Frappé、Latte | `theme.css` 里四个 flavor 的 `--ctp-*` 变量 |
| Dracula 官方 Obsidian 主题 | Dracula | `--background-primary` / `--text-normal` / `--text-tag` |
| Nord 官方 Obsidian 主题 | Nord | `--dark0..2` / `--light0..2` / `--frost1` |
| Rosé Pine 官方 | Moon、Dawn | `--rp-base` / `--rp-text` / `--rp-iris` 等 |
| Tokyo Night（VSCode 主题） | Tokyo Night | `editor.background` / `editor.foreground` / `textLink.foreground` |
| Gruvbox 官方 vim 配色 | Gruvbox | `s:gb.dark0/light1/bright_yellow` |
| 长期固定的标准调色板 | Solarized 深/浅（Ethan Schoonover）、Monokai、Cobalt、One Dark、Vue 深/浅 | 各家公开的固定色板 |

每套取 6 个值：背景、卡片面、正文、次要文字、边框、**强调色**。

**强调色是这轮真正解决问题的地方**。深色主题的背景彼此都是深灰，光看底色分不出 Nord 和 Tokyo Night；能一眼认出来的是链接、当前频道、tab 选中线、按钮、话题标签上的那抹颜色——Nord 是冰蓝，Gruvbox 是暖黄，Catppuccin 是淡紫，Dracula 是紫罗兰。这些元素现在统一走 `--xhs-accent`。

设置面板的色卡也改了：三条色带里第三条用该主题的强调色，右下角并排两个点——左边强调色、右边品牌红，选主题时同时看到"这套是什么味道"和"红标还在不在"。
