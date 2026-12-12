# 免责声明 / Disclaimer

> 本文件为双语版本。中文在前，英文在后。
> This document is bilingual: Chinese first, English below.

---

## 中文

### 1. 非官方产品

本项目（下称"本软件"）是一个**第三方、非官方**的 macOS 应用程序，由个人开发者独立编写。它与小红书（Xiaohongshu / RED / 行吟信息科技（上海）有限公司）及其关联公司**没有任何关系**，未获得其授权、认可、赞助或背书。

本软件的作者不是小红书的员工、代理人或合作伙伴，不代表小红书发表任何意见。

### 2. "小红书"名称与标识

"小红书"、"RED"及其 Logo 是小红书权利人的商标或注册商标。本软件在界面中展示该标识，**仅为指向所加载的网站本身**，属于描述性使用，不表示任何授权关系，也不主张任何商标权利。

本软件的源代码采用 MIT 许可发布，**该许可仅适用于代码本身，不涉及任何第三方商标、标识、内容或服务**。

### 3. 工作原理

本软件是一个**网页容器**：它使用 macOS 系统自带的 `WKWebView` 组件加载 `xiaohongshu.com` 的公开网页，并在本地注入样式表与少量脚本，用于调整版面、字体与配色。

具体而言：

- 本软件**不抓取、不下载、不缓存、不分发**平台上的任何笔记、图片、视频或用户数据；
- 本软件**不修改、不拦截**平台的接口请求与返回内容；
- 本软件**不绕过**登录、验证码、风控或任何访问控制；
- 本软件的账号登录完全在系统 WebView 内进行，凭据由网站自身管理，本软件不读取、不存储、不外传；
- 本软件的开发者**不收集任何用户数据**，不含统计、埋点、崩溃上报或广告 SDK。

所有内容均由小红书服务器提供，内容的合法性、准确性与版权归属由内容提供方及发布者负责。

### 4. 使用风险由使用者承担

使用本软件可能带来的风险包括但不限于：

- **账号风险**：平台的服务条款可能不允许通过非官方客户端访问，理论上存在被限制、封禁的可能。是否使用由你自行判断。
- **功能风险**：平台改版会导致样式注入失效、页面错乱或功能不可用，作者不保证持续维护。
- **数据风险**：本软件不提供任何数据备份能力。请勿将其作为唯一访问途径。

**你使用本软件即表示你已知悉并自行承担上述风险。** 在适用法律允许的最大范围内，作者不对因使用或无法使用本软件而产生的任何直接或间接损失承担责任。

### 5. 使用范围

本软件供**个人、非商业**的学习与日常阅读使用。禁止用于：

- 任何形式的商业用途、二次销售或付费分发；
- 批量抓取、爬取、镜像或转载平台内容；
- 绕过平台的技术措施、访问控制或付费墙；
- 任何违反当地法律法规或平台服务条款的用途。

### 6. 无担保

本软件按"现状"提供，不附带任何明示或暗示的担保，包括但不限于适销性、特定用途适用性与不侵权担保。

### 7. 权利主张

如果你是权利持有人，认为本项目侵犯了你的合法权益，请通过仓库的 Issue 或邮件联系作者。作者会在核实后**立即删除相关内容或停止项目**，无需进入法律程序。

---

## English

### 1. Unofficial Product

This project ("the Software") is an **unofficial, third-party** macOS application written independently by an individual developer. It is **not affiliated with, authorized by, endorsed by, sponsored by, or in any way connected to** Xiaohongshu / RED (Xingyin Information Technology (Shanghai) Co., Ltd.) or any of its affiliates.

The author is not an employee, agent, or partner of Xiaohongshu, and nothing in this project represents the views of Xiaohongshu.

### 2. Name and Marks

"小红书", "RED", and their logos are trademarks or registered trademarks of their respective owners. The mark is displayed in the Software **solely to refer to the website being loaded**. This is descriptive use; it implies no authorization and claims no trademark rights.

The source code is released under the MIT License. **That license covers the code only** — not any third-party trademark, logo, content, or service.

### 3. How It Works

The Software is a **web container**. It loads the public website `xiaohongshu.com` through macOS's built-in `WKWebView` and injects local stylesheets and a small amount of script to adjust layout, typography, and color.

Specifically, the Software:

- does **not** scrape, download, cache, or redistribute any notes, images, videos, or user data from the platform;
- does **not** modify or intercept the platform's API requests or responses;
- does **not** bypass login, CAPTCHA, risk control, or any access restriction;
- performs sign-in entirely inside the system WebView — credentials are managed by the website itself and are never read, stored, or transmitted by the Software;
- collects **no user data whatsoever** — no analytics, telemetry, crash reporting, or advertising SDKs.

All content is served by Xiaohongshu's servers. Responsibility for that content rests with the platform and the users who post it.

### 4. Use at Your Own Risk

Risks of using the Software include, but are not limited to:

- **Account risk.** The platform's Terms of Service may not permit access through unofficial clients; in theory, restrictions or bans are possible. Whether to use it is your decision.
- **Functionality risk.** Platform redesigns can break the injected styles, causing visual or functional issues. No maintenance is guaranteed.
- **Data risk.** The Software provides no backup capability. Do not rely on it as your only means of access.

**By using the Software you acknowledge and accept these risks.** To the maximum extent permitted by applicable law, the author accepts no liability for any direct or indirect loss arising from the use of, or inability to use, the Software.

### 5. Permitted Use

The Software is intended for **personal, non-commercial** learning and everyday reading. You may not use it for:

- any commercial purpose, resale, or paid distribution;
- bulk scraping, crawling, mirroring, or republishing of platform content;
- circumventing technical measures, access controls, or paywalls;
- any use that violates applicable law or the platform's Terms of Service.

### 6. No Warranty

The Software is provided "AS IS", without warranty of any kind, express or implied, including but not limited to the warranties of merchantability, fitness for a particular purpose, and non-infringement.

### 7. Takedown

If you are a rights holder and believe this project infringes your rights, please contact the author via a repository Issue or email. Upon verification the author will **remove the material or shut the project down immediately**, without requiring legal proceedings.
