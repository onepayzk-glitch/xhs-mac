# 参与改进

这是一个个人项目，接受 Issue 和 Pull Request，但不承诺响应时间。

## 报告问题

先搜一下已有 Issue。报的时候请带上：

- macOS 版本、机器架构（Intel / Apple Silicon）
- 应用版本（「关于」里，或 `defaults read ~/Applications/小红书.app/Contents/Info.plist CFBundleShortVersionString`）
- 当前用的主题、字体、设备模式
- 出问题的页面 URL
- 截图（**打码自己的头像、昵称和私信内容**）

样式问题如果可以，请附上 `F12` 式的证据：在设置里打开任意页面，右键 →「检查元素」在成品里不可用，所以更实际的做法是描述是哪个区域、什么颜色不对。

## 提交代码

```bash
git clone https://github.com/onepayzk-glitch/xhs-mac.git
cd xhs-mac
./build.sh --arm64-only
```

改完请确认：

- `./build.sh` 无警告级别以上的编译错误
- 首页、通知页、创作者中心、设置面板四个地方都点一遍，深色和浅色主题各看一次
- 没有引入第三方依赖

**主题相关**：新增或调整配色时，色值必须来自公开发布的主题文件，并在 `Sources/ReadingSettings.swift` 的注释里写明出处链接。自创配色不会被合并——这个项目从第一版起就因为自创配色返工过两次。

**样式热修**：`Sources/ReaderStyle.swift` 里的 `baseCSS` 是唯一注入 CSS 的地方，`runtimeScript` 是唯一注入 JS 的地方，不要在其他文件里另起一套。

## 不要做的事

- 不要加下载、离线缓存、批量抓取功能
- 不要试图绕过登录、验证码或风控
- 不要引入统计、埋点、崩溃上报
- 不要在样式里写死某个第三方主题的色值而不注明来源

## 许可

提交即表示你同意以 MIT 许可发布你的贡献。
