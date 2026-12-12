//
//  ReaderStyle.swift
//
//  生成注入到网页的样式表与运行时脚本。
//
//  设计原则：所有主题规则一次性注入为静态样式表，运行时只切换 <html> 上的
//  class 与 CSS 变量。切换主题因此是零重排成本的操作，不重载页面、不增加内存。
//

import Foundation

enum ReaderStyle {

    // MARK: - 静态样式表（含全部主题）

    static let baseCSS: String = {
        var css = """
        /* ===================== 变量与主题 ===================== */
        html.__xhs-themed {
          --xhs-bg: #ffffff;
          --xhs-surface: #ffffff;
          --xhs-fg: #1a1a1a;
          --xhs-fg-2: #8a8a8e;
          --xhs-border: #e8e8ec;
          --xhs-accent: #ff2442;
        }

        """

        for theme in ReadingThemes.all where theme.id != "original" {
            css += """
            html.__xhs-theme-\(theme.id) {
              --xhs-bg: \(theme.background);
              --xhs-surface: \(theme.surface);
              --xhs-fg: \(theme.textPrimary);
              --xhs-fg-2: \(theme.textSecondary);
              --xhs-border: \(theme.border);
              --xhs-accent: \(theme.accent);
            }

            """
        }

        css += """
        /* ===================== 底色 ===================== */
        html.__xhs-themed,
        html.__xhs-themed body,
        html.__xhs-themed #app,
        html.__xhs-themed .main-container,
        html.__xhs-themed .with-side-bar,
        html.__xhs-themed .main-content,
        html.__xhs-themed .feeds-page,
        html.__xhs-themed .header-container,
        html.__xhs-themed header.mask-paper,
        html.__xhs-themed .side-bar,
        html.__xhs-themed .note-detail-mask,
        html.__xhs-themed .note-container,
        html.__xhs-themed .note-scroller,
        html.__xhs-themed .note-content,
        html.__xhs-themed .note-wrapper,
        html.__xhs-themed .detail,
        html.__xhs-themed .content-container {
          background-color: var(--xhs-bg) !important;
          background-image: none !important;
        }

        /* header 的磨砂与半透明遮罩一并去掉，避免深色下泛白 */
        html.__xhs-themed header.mask-paper,
        html.__xhs-themed .header-container {
          -webkit-backdrop-filter: none !important;
          backdrop-filter: none !important;
          border-bottom-color: var(--xhs-border) !important;
        }

        /* 布局中间层保持透明，露出统一底色 */
        html.__xhs-themed .channel-container,
        html.__xhs-themed .scroll-container,
        html.__xhs-themed .feeds-container,
        html.__xhs-themed .content-container > div {
          background-color: transparent !important;
          background-image: none !important;
        }

        /* 内联白底容器一并接管（排除媒体本身） */
        html.__xhs-themed [style*="rgb(255, 255, 255)"]:not(img):not(video):not(svg),
        html.__xhs-themed [style*="background: #fff"]:not(img):not(video),
        html.__xhs-themed [style*="background:#fff"]:not(img):not(video),
        html.__xhs-themed [style*="background-color:#fff"]:not(img):not(video) {
          background-color: var(--xhs-surface) !important;
        }

        /* ===================== 文字 ===================== */
        html.__xhs-themed body {
          color: var(--xhs-fg) !important;
        }

        html.__xhs-themed [style*="color: rgb(51, 51, 51)"],
        html.__xhs-themed [style*="color: rgb(0, 0, 0)"],
        html.__xhs-themed [style*="color: #333"],
        html.__xhs-themed [style*="color:#333"],
        html.__xhs-themed [style*="color: #000"],
        html.__xhs-themed .note-item .title,
        html.__xhs-themed .note-item .footer,
        html.__xhs-themed .note-item .author,
        html.__xhs-themed .note-item .name,
        html.__xhs-themed .title,
        html.__xhs-themed .desc,
        html.__xhs-themed .note-text,
        html.__xhs-themed .side-bar span,
        html.__xhs-themed .side-bar a,
        html.__xhs-themed .side-bar div {
          color: var(--xhs-fg) !important;
        }

        /* 顶部频道 tab */
        html.__xhs-themed .channel,
        html.__xhs-themed .content-container .channel,
        html.__xhs-themed .content-container a,
        html.__xhs-themed .content-container span {
          color: var(--xhs-fg-2) !important;
        }

        html.__xhs-themed .channel.active,
        html.__xhs-themed .active .channel,
        html.__xhs-themed .channel.active span,
        html.__xhs-themed .content-container .active,
        html.__xhs-themed .content-container .active span {
          color: var(--xhs-fg) !important;
        }

        /* 顶部右侧文字入口 */
        html.__xhs-themed .header-container a,
        html.__xhs-themed .header-container span,
        html.__xhs-themed .header-container div {
          color: var(--xhs-fg) !important;
        }

        html.__xhs-themed .note-item .footer .count,
        html.__xhs-themed .note-item .like-wrapper .count,
        html.__xhs-themed .time,
        html.__xhs-themed .sub,
        html.__xhs-themed .secondary,
        html.__xhs-themed .app-info {
          color: var(--xhs-fg-2) !important;
        }

        /* 图标跟随主题；品牌 logo 与图片不受影响 */
        html.__xhs-themed .side-bar svg,
        html.__xhs-themed .side-bar svg path,
        html.__xhs-themed .icon,
        html.__xhs-themed .icon path {
          fill: var(--xhs-fg) !important;
          color: var(--xhs-fg) !important;
        }

        /* logo 保护：永远保持原色、原样，确保品牌醒目 */
        html.__xhs-themed img,
        html.__xhs-themed video,
        html.__xhs-themed canvas,
        html.__xhs-themed .header-logo,
        html.__xhs-themed [class*="logo"],
        html.__xhs-themed [class*="logo"] * {
          filter: none !important;
        }

        /* ===================== 深色兼容层 =====================
           站点大量区域把颜色写死在组件样式里（消息页整片深灰字落在深色底上
           几乎看不见，顶部 tab 又留着纯白底），靠枚举类名永远覆盖不全。
           这里由 retint() 按元素「实际算出来的颜色」打标记，再由下面几条
           规则统一改写。标记随主题切换清理，浅色主题下完全不生效。 */
        [data-xhs-tint-bg] {
          background-color: var(--xhs-surface) !important;
        }
        /* 面积够大的白底（整页容器、大面板）压到页面底色，
           小卡片仍用 surface，这样层次不会被抹平。 */
        [data-xhs-tint-base] {
          background-color: var(--xhs-bg) !important;
          background-image: none !important;
        }
        [data-xhs-tint-fg] {
          color: var(--xhs-fg) !important;
        }
        [data-xhs-tint-border] {
          border-color: var(--xhs-border) !important;
        }
        [data-xhs-tint-fill] {
          fill: var(--xhs-fg) !important;
          stroke: var(--xhs-fg) !important;
        }

        /* 吸顶条与悬浮控件：这类元素是「先存在、后变可见」，
           MutationObserver 抓不到它们的出现时机，直接给规则。 */
        html.__xhs-dark .reds-sticky,
        html.__xhs-dark .back-top,
        html.__xhs-dark .tip-container,
        html.__xhs-dark .btn-wrapper,
        html.__xhs-dark [class*="sticky"],
        html.__xhs-dark [class*="header-fixed"] {
          /* 用页面底色而不是卡片色：这些条本身比内容区窄，
             铺卡片色会在右侧留一道突兀的方块边界。 */
          background-color: var(--xhs-bg) !important;
          border-color: var(--xhs-border) !important;
        }
        html.__xhs-dark .reds-sticky *,
        html.__xhs-dark [class*="sticky"] * {
          color: var(--xhs-fg) !important;
        }

        /* 深色主题下搜索框、输入框的灰底再压一档 */
        html.__xhs-dark .input-box,
        html.__xhs-dark .search-input {
          background-color: var(--xhs-surface) !important;
        }

        /* ===================== 强调色 =====================
           深色主题之间，背景和正文都是"深灰 + 浅灰"，彼此看不出差别。
           真正让人认出 Monokai（黄绿）、Cobalt（橙黄）、Nord（冷蓝）、
           One Dark（蓝紫）的，是下面这些地方：链接、选中态、按钮、标签。 */
        html.__xhs-themed a:hover,
        html.__xhs-themed a:hover span {
          color: var(--xhs-accent) !important;
        }

        /* 侧栏当前所在频道 */
        html.__xhs-themed .side-bar .active-channel .channel,
        html.__xhs-themed .side-bar .active-channel .channel span,
        html.__xhs-themed .side-bar li.active-channel a {
          color: var(--xhs-accent) !important;
        }
        /* 强调色底色要画在 li 上：站点给 li 的就是整行宽度 + 999px 圆角，
           而里面那个 a 是左右各内缩 14px 的子块、圆角为 0，
           直接给 a 上色就是一块方角矩形，看着像贴错了位置。 */
        html.__xhs-themed .side-bar li.active-channel {
          background-color: color-mix(in srgb, var(--xhs-accent) 14%, transparent) !important;
          border-radius: 999px !important;
        }
        html.__xhs-themed .side-bar .active-channel a,
        html.__xhs-themed .side-bar .active-channel a:hover {
          background-color: transparent !important;
        }
        html.__xhs-themed .side-bar .active-channel svg,
        html.__xhs-themed .side-bar .active-channel use {
          fill: var(--xhs-accent) !important;
          color: var(--xhs-accent) !important;
        }

        /* tab 选中下划线与文字 */
        html.__xhs-themed .tabs .tab-active,
        html.__xhs-themed .tab .active,
        html.__xhs-themed [class*="tab"][class*="active"] {
          color: var(--xhs-accent) !important;
        }
        html.__xhs-themed .tabs .tab-active::after,
        html.__xhs-themed .tab .active::after {
          background-color: var(--xhs-accent) !important;
        }

        /* 主按钮 */
        html.__xhs-themed .reds-button.primary,
        html.__xhs-themed .btn.primary,
        html.__xhs-themed button.primary,
        html.__xhs-themed .submit-btn {
          background-color: var(--xhs-accent) !important;
          border-color: var(--xhs-accent) !important;
          color: #fff !important;
        }

        /* 话题 / 标签 */
        html.__xhs-themed .tag,
        html.__xhs-themed .note-text .tag,
        html.__xhs-themed a.tag {
          color: var(--xhs-accent) !important;
        }

        /* 进度条、焦点、选中文字 */
        html.__xhs-themed .progress-bar,
        html.__xhs-themed [class*="progress"] [class*="bar"] {
          background-color: var(--xhs-accent) !important;
        }
        html.__xhs-themed input:focus,
        html.__xhs-themed textarea:focus {
          border-color: var(--xhs-accent) !important;
          box-shadow: 0 0 0 2px color-mix(in srgb, var(--xhs-accent) 25%, transparent) !important;
        }
        html.__xhs-themed ::selection {
          background: color-mix(in srgb, var(--xhs-accent) 30%, transparent) !important;
        }

        /* ===================== 表面 / 边框 ===================== */
        html.__xhs-themed input,
        html.__xhs-themed textarea,
        html.__xhs-themed .search-input,
        html.__xhs-themed .search-input input,
        html.__xhs-themed .modal,
        html.__xhs-themed .dialog,
        html.__xhs-themed .popover,
        html.__xhs-themed .dropdown {
          background-color: var(--xhs-surface) !important;
          color: var(--xhs-fg) !important;
          border-color: var(--xhs-border) !important;
        }

        html.__xhs-themed input::placeholder,
        html.__xhs-themed textarea::placeholder {
          color: var(--xhs-fg-2) !important;
        }

        html.__xhs-themed hr,
        html.__xhs-themed .divider {
          border-color: var(--xhs-border) !important;
          background-color: var(--xhs-border) !important;
        }

        /* 深色主题下图片圆角外露的白边 */
        html.__xhs-themed .note-item .cover,
        html.__xhs-themed .note-item img {
          background-color: var(--xhs-surface) !important;
        }

        /* ===================== 字体 ===================== */
        html.__xhs-font-custom body,
        html.__xhs-font-custom body *:not(svg):not(path):not(use):not(i) {
          font-family: var(--xhs-font) !important;
        }

        /* ===================== 滚动条 ===================== */
        html.__xhs-noscrollbar ::-webkit-scrollbar {
          width: 0 !important;
          height: 0 !important;
          display: none !important;
        }

        /* ===================== 顶部压缩 =====================
           官方 header 72px + 频道条 72px，一屏近 150px 是横幅。
           阅读优先：header 压到 52，搜索框收紧，频道关键词条整条去掉。 */
        header.mask-paper,
        header.mask-paper .header-container {
          height: 52px !important;
          min-height: 52px !important;
          padding-top: 0 !important;
          padding-bottom: 0 !important;
        }

        .header-logo {
          width: 56px !important;
          height: auto !important;
        }

        .input-box,
        .input-box .search-input {
          height: 32px !important;
          min-height: 32px !important;
          border-radius: 16px !important;
          font-size: 13px !important;
        }

        .input-box .search-input {
          padding-left: 14px !important;
        }

        /* 频道关键词条：整条分类标签占掉 72px，阅读流里用不上 */
        .channel-container,
        .channel-scroll-container {
          display: none !important;
        }

        /* header 是 fixed 悬浮的，不占位。频道条去掉后内容会钻到 header 底下，
           这里按 header 高度（52）+ 16 间距留出顶部空间。 */
        .feeds-page {
          padding-top: 68px !important;
          margin-top: 0 !important;
        }


        /* 说明：这里曾经用 CSS 多列把站点四个绝对定位的卡片重排成 5–6 列。
           效果是好看了，但站点的信息流是虚拟列表：它用自己那套绝对坐标
           判断"是否滚到底"，重排之后两边坐标对不上，它会一直以为还没到底，
           于是永远不再加载下一页（实测滚到底也只停在 30 条）。
           现在这块整段删掉，卡片尺寸与列数交给站点自己按窗口宽度算。 */

        /* 头像固定 20px，并关掉 flex 伸缩，防止再次被内容撑开 */
        html.__xhs-themed .note-item .author-wrapper .avatar-container,
        html.__xhs-themed .note-item .author-wrapper .avatar-container img,
        html.__xhs-themed .note-item .avatar-container,
        html.__xhs-themed .note-item .avatar-container img {
          width: 20px !important;
          height: 20px !important;
          min-width: 20px !important;
          min-height: 20px !important;
          max-width: 20px !important;
          max-height: 20px !important;
          flex: 0 0 20px !important;
          border-radius: 50% !important;
          object-fit: cover !important;
          overflow: hidden !important;
        }

        /* ===================== 侧栏贴合内容 =====================
           官方侧栏固定 223px，导航项右侧留白约 100px，
           而阅读才是重点。这里让侧栏收缩到最长导航项的自然宽度，
           左右内边距对称，胶囊背景仍然等宽。 */
        html:not(.__xhs-sidebar-hidden) .side-bar {
          width: max-content !important;
          /* 底部「关于我们」是绝对定位，不参与 max-content 计算，
             没有下限会被裁成「关于我」。 */
          min-width: 116px !important;
          max-width: none !important;
        }

        html:not(.__xhs-sidebar-hidden) .side-bar .channel-list,
        html:not(.__xhs-sidebar-hidden) .side-bar .channel-list-content {
          width: auto !important;
          min-width: 0 !important;
        }

        /* li 左右对称内边距，宽度交给容器，保证每一项胶囊等长 */
        html:not(.__xhs-sidebar-hidden) .side-bar li,
        html:not(.__xhs-sidebar-hidden) .side-bar .information-wrapper,
        html:not(.__xhs-sidebar-hidden) .side-bar .about-us-block {
          padding-left: 14px !important;
          padding-right: 14px !important;
        }

        html:not(.__xhs-sidebar-hidden) .side-bar .link-wrapper,
        html:not(.__xhs-sidebar-hidden) .side-bar .channel {
          white-space: nowrap !important;
        }

        /* 「更多」弹层：站点让弹层宽度跟着侧栏走，侧栏压到 116px 后
           11 个条目全挤在 112px 里，每条都折行，看起来就是一坨字。
           这里给它固定宽度，和侧栏宽度彻底解耦。 */
        html:not(.__xhs-sidebar-hidden) .side-bar .information-pad {
          width: 212px !important;
          min-width: 212px !important;
          padding: 8px 0 !important;
          background: var(--xhs-surface) !important;
          border: 1px solid var(--xhs-border) !important;
          border-radius: 12px !important;
          box-shadow: 0 12px 32px rgba(0, 0, 0, 0.18) !important;
          overflow: visible !important;
        }
        html:not(.__xhs-sidebar-hidden) .side-bar .information-container,
        html:not(.__xhs-sidebar-hidden) .side-bar .information-wrapper {
          overflow: visible !important;
        }
        html:not(.__xhs-sidebar-hidden) .information-pad .menu-item {
          height: 34px !important;
          min-height: 34px !important;
          display: flex !important;
          align-items: center !important;
          justify-content: space-between !important;
          line-height: 1.4 !important;
          white-space: nowrap !important;
          padding: 0 14px !important;
          margin: 0 8px !important;
          border-radius: 8px !important;
          font-size: 13px !important;
          color: var(--xhs-fg) !important;
        }
        html:not(.__xhs-sidebar-hidden) .information-pad .menu-item span {
          font-size: 13px !important;
          white-space: nowrap !important;
          overflow: hidden !important;
          text-overflow: ellipsis !important;
        }
        html:not(.__xhs-sidebar-hidden) .information-pad .menu-item:hover {
          background: var(--xhs-bg) !important;
        }
        html:not(.__xhs-sidebar-hidden) .information-pad .menu-item .icon {
          flex: 0 0 auto !important;
          opacity: 0.5 !important;
        }
        html:not(.__xhs-sidebar-hidden) .information-pad .divider {
          margin: 6px 18px !important;
          background: var(--xhs-border) !important;
        }

        /* 底部备案信息在窄栏里会挤成多行，没有阅读价值 */
        html:not(.__xhs-sidebar-hidden) .side-bar .app-info {
          display: none !important;
        }

        html:not(.__xhs-sidebar-hidden) .side-bar .divider {
          width: auto !important;
          margin-left: 14px !important;
          margin-right: 14px !important;
        }

        html:not(.__xhs-sidebar-hidden) .side-bar .information-container {
          width: max-content !important;
          min-width: 0 !important;
        }

        /* ===================== 侧栏收起 ===================== */
        html.__xhs-sidebar-hidden .side-bar {
          display: none !important;
        }

        /* ===================== 内容宽度上限 ===================== */
        html.__xhs-limited .feeds-container,
        html.__xhs-limited .note-container,
        html.__xhs-limited .note-content,
        html.__xhs-limited .main-container {
          max-width: var(--xhs-max-width, 1200px) !important;
          margin-left: auto !important;
          margin-right: auto !important;
        }

        /* ===================== 多图翻页 ===================== */
        /* 站点自带的左右箭头 60×60 但几乎透明，只有悬停才看得见；
           这里改成常显的深色圆形按钮，边缘高对比，点哪儿都很明确。 */
        html.__xhs-themed .arrow-controller {
          width: 46px !important;
          height: 46px !important;
          border-radius: 50% !important;
          background: rgba(0, 0, 0, 0.45) !important;
          border: 1px solid rgba(255, 255, 255, 0.2) !important;
          box-shadow: 0 4px 14px rgba(0, 0, 0, 0.25) !important;
          opacity: 1 !important;
          display: flex !important;
          align-items: center !important;
          justify-content: center !important;
          transition: background-color 0.16s ease, transform 0.16s ease !important;
        }
        html.__xhs-themed .arrow-controller:hover {
          background: var(--xhs-accent, #ff2442) !important;
          transform: scale(1.06);
        }
        html.__xhs-themed .arrow-controller.forbidden {
          opacity: 0 !important;
          pointer-events: none !important;
        }
        html.__xhs-themed .arrow-controller .arrow,
        html.__xhs-themed .arrow-controller svg {
          filter: brightness(0) invert(1) !important;
          width: 18px !important;
          height: 18px !important;
          margin: 0 !important;
        }

        /* 页码点原本 12×24、贴在图底白底上，看不出来；改成玻璃胶囊里的小圆点 */
        html.__xhs-themed .slider-pagination-container.pagination-media-container {
          display: flex !important;
          justify-content: center !important;
          align-items: flex-end !important;
          height: auto !important;
          min-height: 40px !important;
          padding-bottom: 14px !important;
        }
        html.__xhs-themed .pagination-list {
          display: flex !important;
          align-items: center !important;
          gap: 6px !important;
          height: auto !important;
          padding: 6px 10px !important;
          border-radius: 999px !important;
          background: rgba(0, 0, 0, 0.45) !important;
          backdrop-filter: blur(6px);
        }
        html.__xhs-themed .pagination-item {
          width: 6px !important;
          height: 6px !important;
          border-radius: 999px !important;
          background: rgba(255, 255, 255, 0.5) !important;
          transition: width 0.16s ease, background-color 0.16s ease !important;
        }
        html.__xhs-themed .pagination-item.active {
          width: 16px !important;
          background: #ffffff !important;
        }

        /* 自绘左右翻页按钮：站点那对箭头只有悬停才出现、对比度也低，
           这里直接常显两个大圆按钮，手感按 macOS 阅读器来。 */
        .xhs-nav-btn {
          position: absolute;
          top: 50%;
          transform: translateY(-50%);
          z-index: 9;
          width: 46px;
          height: 46px;
          display: flex;
          align-items: center;
          justify-content: center;
          padding: 0;
          border: 1px solid rgba(255, 255, 255, 0.22);
          border-radius: 50%;
          background: rgba(0, 0, 0, 0.42);
          color: #ffffff;
          cursor: pointer;
          backdrop-filter: blur(6px);
          box-shadow: 0 4px 14px rgba(0, 0, 0, 0.25);
          opacity: 0.92;
          transition: background-color 0.16s ease, opacity 0.16s ease, transform 0.16s ease;
        }
        .xhs-nav-btn.prev { left: 14px; }
        .xhs-nav-btn.next { right: 14px; }
        .xhs-nav-btn:hover {
          background: var(--xhs-accent, #ff2442);
          border-color: transparent;
          opacity: 1;
        }
        .xhs-nav-btn:active { transform: translateY(-50%) scale(0.94); }

        /* ===================== 动效 ===================== */
        html.__xhs-reduce-motion *,
        html.__xhs-reduce-motion *::before,
        html.__xhs-reduce-motion *::after {
          animation-duration: 0.001ms !important;
          animation-iteration-count: 1 !important;
          transition-duration: 0.001ms !important;
          scroll-behavior: auto !important;
        }

        """

        return css
    }()

    // MARK: - 运行时脚本

    static let runtimeScript: String = {
        """
        (function () {
          if (window.__xhsReader) { return; }

          var BASE_CSS = \(jsString(baseCSS));
          var STYLE_ID = '__xhs_reader_style__';
          var CUSTOM_ID = '__xhs_reader_custom__';
          var THEME_IDS = \(jsArray(ReadingThemes.all.map { $0.id }));

          function ensureStyle(id, css) {
            var el = document.getElementById(id);
            if (!el) {
              el = document.createElement('style');
              el.id = id;
              (document.head || document.documentElement).appendChild(el);
            }
            if (css !== undefined && el.textContent !== css) {
              el.textContent = css;
            }
            return el;
          }

          function ensureBase() {
            ensureStyle(STYLE_ID, BASE_CSS);
          }

          // 频道关键词条：CSS 的 display:none 被站点自己的样式盖住过，
          // 这里直接写 inline important，并随 DOM 重建反复压一次。
          function hideChannels() {
            // 注意：侧栏列表的容器也叫 ul.channel-list，
            // 一旦把它写进选择器，整列导航会被一起干掉（只剩图标都算运气好）。
            // 只压真正的顶部频道条这两层。
            var nodes = document.querySelectorAll(
              '.channel-container, .channel-scroll-container');
            for (var i = 0; i < nodes.length; i++) {
              nodes[i].style.setProperty('display', 'none', 'important');
              nodes[i].style.setProperty('height', '0', 'important');
              nodes[i].style.setProperty('overflow', 'hidden', 'important');
            }
          }

          // 按可见文本压掉指定入口（创作中心 / 业务合作 / 关于我们）
          var EXTRA_TEXTS = ['创作中心', '业务合作', '关于我们'];
          // 站点的「更多」弹层里只有它自己的设置，把我们的阅读设置也放进去，
          // 点击后通过自定义 scheme 交回原生侧打开面板。
          function ensureReadingEntry() {
            var pad = document.querySelector('.side-bar .information-pad .container');
            if (!pad) { return; }
            if (pad.querySelector('[data-xhs-reading]')) { return; }
            var group = document.createElement('div');
            group.setAttribute('data-xhs-reading', '');
            var item = document.createElement('div');
            item.className = 'menu-item hover-effect';
            item.style.cursor = 'pointer';
            var label = document.createElement('span');
            label.textContent = '阅读设置…';
            item.appendChild(label);
            var icon = document.createElement('div');
            icon.className = 'icon';
            icon.innerHTML = '<svg class="reds-icon" width="16" height="16" viewBox="0 0 24 24">' +
              '<path fill="currentColor" d="M12 15.5A3.5 3.5 0 1 1 15.5 12 3.5 3.5 0 0 1 12 15.5zm7.4-2.6l2 1.6-2 3.4-2.4-1a7.6 7.6 0 0 1-1.7 1l-.4 2.5h-4l-.4-2.5a7.6 7.6 0 0 1-1.7-1l-2.4 1-2-3.4 2-1.6a7.7 7.7 0 0 1 0-2l-2-1.6 2-3.4 2.4 1a7.6 7.6 0 0 1 1.7-1l.4-2.5h4l.4 2.5a7.6 7.6 0 0 1 1.7 1l2.4-1 2 3.4-2 1.6a7.7 7.7 0 0 1 0 2z"/></svg>';
            item.appendChild(icon);
            item.addEventListener('click', function (ev) {
              ev.preventDefault();
              ev.stopPropagation();
              window.location.href = 'xhsapp://settings';
            });
            group.appendChild(item);
            var divider = document.createElement('div');
            divider.className = 'divider';
            divider.style.margin = '6px 12px';
            pad.insertBefore(divider, pad.firstChild);
            pad.insertBefore(group, pad.firstChild);
          }

          // 「更多」弹层是点开才创建、关掉就销毁的，光靠 1.2 秒定时器补，
          // 用户点开时常常还没轮到那一拍，看起来就是"设置没了"。
          // 这里在鼠标进入信息区时就补、DOM 一变也补，30ms 合并。
          var ensureScheduled = false;
          function scheduleEnsureEntry() {
            if (ensureScheduled) { return; }
            ensureScheduled = true;
            setTimeout(function () {
              ensureScheduled = false;
              ensureReadingEntry();
            }, 30);
          }

          function watchMenu() {
            document.addEventListener('mouseover', function (ev) {
              var t = ev.target;
              if (t && t.closest && t.closest('.information-container')) { scheduleEnsureEntry(); }
            }, true);
            document.addEventListener('click', function (ev) {
              var t = ev.target;
              if (t && t.closest && t.closest('.information-container')) { scheduleEnsureEntry(); }
            }, true);
            if (!document.body) { return; }
            new MutationObserver(function (muts) {
              for (var i = 0; i < muts.length; i++) {
                var nodes = muts[i].addedNodes;
                for (var j = 0; j < nodes.length; j++) {
                  var n = nodes[j];
                  if (n.nodeType !== 1) { continue; }
                  if (n.classList && n.classList.contains('information-pad')) { scheduleEnsureEntry(); return; }
                  if (n.querySelector && n.querySelector('.information-pad')) { scheduleEnsureEntry(); return; }
                }
              }
            }).observe(document.body, { childList: true, subtree: true });
          }

          function hideExtras() {
            // 只压备案与协议块，底部的「更多」要留着（里面是帮助与设置入口）
            var infos = document.querySelectorAll('.app-info, .about-us-block');
            for (var k = 0; k < infos.length; k++) {
              infos[k].style.setProperty('display', 'none', 'important');
            }
            // 侧栏里除导航列表之外的兄弟节点默认收掉，
            // 但含「更多」的那块必须留下。
            var bars = document.querySelectorAll('.side-bar');
            for (var b = 0; b < bars.length; b++) {
              var keep = bars[b].querySelector('ul.channel-list');
              if (!keep) continue;
              var kids = bars[b].children;
              for (var c = 0; c < kids.length; c++) {
                var ch = kids[c];
                if (ch === keep || ch.contains(keep)) continue;
                var label = (ch.textContent || '').replace(/\\s+/g, '');
                if (label.indexOf('更多') >= 0) continue;
                ch.style.setProperty('display', 'none', 'important');
              }
            }
            ensureReadingEntry();
            // 顶部「创作中心 / 业务合作」、侧栏「关于我们」这类运营入口。
            // 只认 <a>、侧栏 <li> 和菜单项三种，不再整页扫 a/div/span/li——
            // 那个选择器在长列表页上要遍历上万个节点，每次 apply 都明显掉帧。
            // 命中的节点打标记，后续 apply 直接跳过。
            var nodes = document.querySelectorAll('a, button, .side-bar *, .information-pad .menu-item');
            for (var i = 0; i < nodes.length; i++) {
              var el = nodes[i];
              if (el.__xhsHidden) continue;
              var t = (el.textContent || '').trim();
              if (t.length === 0 || t.length > 6) continue;
              if (EXTRA_TEXTS.indexOf(t) < 0) continue;
              if (el.children.length > 2) continue;
              el.__xhsHidden = true;
              el.style.setProperty('display', 'none', 'important');
            }
          }

          var patches = [];
          var current = null;

          function restorePatches() {
            for (var i = 0; i < patches.length; i++) {
              var p = patches[i];
              p.el.style[p.prop] = p.orig;
            }
            patches = [];
          }

          function applySidebar(hidden) {
            restorePatches();
            var root = document.documentElement;
            root.classList.toggle('__xhs-sidebar-hidden', !!hidden);

            // 锚点必须落在真正带 235px 缩进的那一层上，否则往上找永远找不到它。
            // 首页是 .feeds-container，通知 / 消息页是 .with-side-bar，
            // 它的子级（.notification-page 之类）还带着一个居中的 margin-left。
            var anchor = document.querySelector('.feeds-container')
                      || document.querySelector('.with-side-bar')
                      || document.querySelector('.main-content')
                      || document.querySelector('.layout')
                      || document.querySelector('#app');
            if (!anchor) { return; }

            // 侧栏实际宽度：hidden 时为 0，否则读收缩后的真实宽度。
            // 读不到（结构变化）就退回官方 223px，避免内容钻到侧栏底下。
            var offset = 0;
            if (!hidden) {
              var bar = document.querySelector('.side-bar');
              var barWidth = bar ? Math.round(bar.getBoundingClientRect().width) : 0;
              if (!barWidth || barWidth > 400) { barWidth = 223; }
              offset = barWidth + 24; // 12 左边距 + 侧栏 + 12 间隙
            }

            // 官方用 235 给侧栏让位，改成收窄后的新值；
            // 其余较小的内边距（内容容器自带的 6、70 之类）清零，
            // 否则会叠在 offset 上，侧栏和内容之间多出一道空档。
            // 子级自带居中偏移的（.notification-page: margin-left 117），
            // 留着会叠在缩进上，内容被推到屏幕中间。
            var hosts = document.querySelectorAll('.with-side-bar, .main-content, .layout');
            for (var h = 0; h < hosts.length; h++) {
              for (var c = 0; c < hosts[h].children.length; c++) {
                var kid = hosts[h].children[c];
                if (kid === document.querySelector('.side-bar')) { continue; }
                var km = parseFloat(getComputedStyle(kid).marginLeft) || 0;
                if (km >= 60) {
                  patches.push({ el: kid, prop: 'marginLeft', orig: kid.style.marginLeft });
                  kid.style.marginLeft = '0px';
                }
              }
            }

            var el = anchor;
            var depth = 0;
            while (el && depth < 12) {
              var cs = getComputedStyle(el);
              var props = ['paddingLeft', 'marginLeft'];
              for (var i = 0; i < props.length; i++) {
                var prop = props[i];
                var value = parseFloat(cs[prop]) || 0;
                if (value >= 60) {
                  patches.push({ el: el, prop: prop, orig: el.style[prop] });
                  el.style[prop] = (value >= 140 ? offset : 0) + 'px';
                }
              }
              el = el.parentElement;
              depth++;
            }
          }

          // ---------- 深色兼容：按实际颜色重绘 ----------
          // 只处理「可见且不透明」的背景与「直接承载文字」的元素，
          // 图片/视频/画布一律跳过，品牌 logo 保持原样。

          var tinted = [];

          function parseColor(str) {
            var m = /rgba?\\(([^)]+)\\)/.exec(str || '');
            if (!m) { return null; }
            var p = m[1].split(',').map(function (v) { return parseFloat(v); });
            if (p.length < 3) { return null; }
            return { r: p[0], g: p[1], b: p[2], a: p.length > 3 ? p[3] : 1 };
          }

          function relLum(c) {
            var f = function (v) {
              v = v / 255;
              return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
            };
            return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
          }

          // 把颜色拆成 HSL。深色主题必须保留色相：浅粉标签压成灰，
          // 整个页面就只剩黑白灰，主题之间的差别也一起没了。
          function rgbToHsl(c) {
            var r = c.r / 255, g = c.g / 255, b = c.b / 255;
            var mx = Math.max(r, g, b), mn = Math.min(r, g, b);
            var h = 0, s = 0, l = (mx + mn) / 2, d = mx - mn;
            if (d > 0.0001) {
              s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
              if (mx === r) { h = ((g - b) / d + (g < b ? 6 : 0)); }
              else if (mx === g) { h = (b - r) / d + 2; }
              else { h = (r - g) / d + 4; }
              h = h * 60;
            }
            return { h: h, s: s, l: l };
          }

          function hslCss(h, s, l, a) {
            return 'hsla(' + Math.round(h) + ',' + Math.round(s * 100) + '%,' +
              Math.round(l * 100) + '%,' + a + ')';
          }

          function paintBg(e, val) {
            if (e.__xhsOrigBg === undefined) {
              var had = e.style.getPropertyValue('background-color');
              e.__xhsHadBg = had !== '';
              e.__xhsOrigBg = had;
            }
            e.style.setProperty('background-color', val, 'important');
            if (!e.__xhsTinted) { e.__xhsTinted = true; tinted.push(e); }
          }

          function paintFg(e, val) {
            if (e.__xhsOrigFg === undefined) {
              var had = e.style.getPropertyValue('color');
              e.__xhsHadFg = had !== '';
              e.__xhsOrigFg = had;
            }
            e.style.setProperty('color', val, 'important');
            if (!e.__xhsTinted) { e.__xhsTinted = true; tinted.push(e); }
          }

          function clearTint() {
            for (var i = 0; i < tinted.length; i++) {
              var el = tinted[i];
              el.removeAttribute('data-xhs-tint-bg');
              el.removeAttribute('data-xhs-tint-base');
              el.removeAttribute('data-xhs-tint-fg');
              el.removeAttribute('data-xhs-tint-border');
              if (el.__xhsOrigBg !== undefined) {
                if (el.__xhsHadBg) { el.style.setProperty('background-color', el.__xhsOrigBg); }
                else { el.style.removeProperty('background-color'); }
                el.__xhsOrigBg = undefined;
              }
              if (el.__xhsOrigFg !== undefined) {
                if (el.__xhsHadFg) { el.style.setProperty('color', el.__xhsOrigFg); }
                else { el.style.removeProperty('color'); }
                el.__xhsOrigFg = undefined;
              }
              el.__xhsTinted = false;
            }
            tinted = [];
          }

          function mark(el, attr) {
            // 用自定义字段去重：巡检每几秒跑一次，不能反复往 tinted 里塞同一个节点
            if (!el.__xhsTinted) {
              el.__xhsTinted = true;
              tinted.push(el);
            }
            el.setAttribute(attr, '');
          }

          function analyzeEl(e) {
            var tag = e.tagName;
            if (!tag) { return; }
            // 已经上过色的节点不再重复读样式：换页、滚动加载时会全页扫 4000 个节点，
            // 每个都 getComputedStyle + getBoundingClientRect 就是几秒白屏的来源。
            if (e.__xhsTinted && e.isConnected) { return; }
            if (tag === 'IMG' || tag === 'VIDEO' || tag === 'CANVAS' ||
                tag === 'SCRIPT' || tag === 'STYLE' || tag === 'IFRAME') { return; }
            var cls = (e.className || '').toString().toLowerCase();
            if (cls.indexOf('logo') >= 0) { return; }

            var r = e.getBoundingClientRect();
            if (r.width < 6 || r.height < 6) { return; }
            var area = r.width * r.height;

            var cs = getComputedStyle(e);

            // --- 背景：浅色一律重绘。阈值放到 0.45，
            //     #999 这类中灰底在深色主题下同样刺眼，以前漏在门外。
            var bg = parseColor(cs.backgroundColor);
            var isLight = false;
            if (bg && bg.a > 0.12 && relLum(bg) > 0.45) { isLight = true; }
            if (!isLight && cs.backgroundImage && cs.backgroundImage !== 'none') {
              var bi = cs.backgroundImage;
              if (bi.indexOf('rgb(255, 255, 255)') >= 0 ||
                  bi.indexOf('rgba(255, 255, 255') >= 0 ||
                  bi.indexOf('#fff') >= 0) {
                isLight = true;
              }
            }
            if (isLight) {
              var hs = bg ? rgbToHsl(bg) : { h: 0, s: 0, l: 1 };
              if (bg && hs.s > 0.18) {
                // 有色彩的浅底（粉色标签、浅黄高亮、浅蓝提示条）：
                // 只压暗，不动色相，页面才不会退化成黑白灰。
                var keepS = Math.min(hs.s, 0.6);
                var newL = 0.17 + keepS * 0.14;
                paintBg(e, hslCss(hs.h, keepS, newL, bg.a > 0.9 ? 1 : bg.a));
              } else {
                mark(e, area > 120000 ? 'data-xhs-tint-base' : 'data-xhs-tint-bg');
              }
            }

            // --- 文字：承载文本且颜色偏暗就提亮。
            //     0.42 覆盖到 #AAA 这一档，深底上再浅就是正常设计的高亮文字了。
            var text = '';
            for (var k = 0; k < e.childNodes.length; k++) {
              if (e.childNodes[k].nodeType === 3) { text += e.childNodes[k].nodeValue; }
            }
            if (text.trim().length) {
              var fg = parseColor(cs.color);
              if (fg && (fg.a <= 0.25 || relLum(fg) < 0.42)) {
                var fh = rgbToHsl(fg);
                if (fh.s > 0.22) {
                  // 彩色文字（品牌红、链接蓝、话题绿）：提亮但保留色相
                  paintFg(e, hslCss(fh.h, Math.min(fh.s, 0.75), 0.72, fg.a > 0.4 ? fg.a : 1));
                } else {
                  mark(e, 'data-xhs-tint-fg');
                }
              }
            }

            // --- 边框：浅色描边在深色主题下会变成发光的白线
            var bw = parseFloat(cs.borderTopWidth) || 0;
            if (bw > 0) {
              var bc = parseColor(cs.borderTopColor);
              if (bc && bc.a > 0.12 && relLum(bc) > 0.45) { mark(e, 'data-xhs-tint-border'); }
            }

            // --- 矢量图标：深色填充提亮（EasyUI / 站点自绘 SVG 都走这里）
            if (tag === 'svg' || tag === 'path' || tag === 'use' || tag === 'g') {
              var fill = parseColor(cs.fill);
              if (fill && fill.a > 0.3 && relLum(fill) < 0.45) {
                mark(e, 'data-xhs-tint-fill');
              }
              var st = parseColor(cs.stroke);
              if (st && st.a > 0.3 && relLum(st) < 0.45 && cs.stroke !== 'none') {
                mark(e, 'data-xhs-tint-fill');
              }
            }
          }

          // ---------- 增量着色：分片执行，绝不长时间占住主线程 ----------
          // 切页、滚动加载会一次插入成百上千个节点，逐个 getComputedStyle
          // 会强制同步布局，一卡就是几百毫秒。这里改成入队 + 每帧最多 6ms
          // 的切片，首屏和切页都不会出现「点一下定一下」。
          var tintQueue = [];
          var tintRunning = false;
          var raf = window.requestAnimationFrame ||
            function (fn) { return setTimeout(fn, 16); };
          // 切片调度用定时器而不是 rAF：窗口被遮挡或站点暂停合成时，
          // rAF 会停摆，着色就永远补不完。定时器慢一点，但一定会跑完。
          var kick = function (fn) { return setTimeout(fn, 0); };

          function enqueueTint(root) {
            if (!root || !root.querySelectorAll) { return; }
            if (!root.__xhsTinted) { tintQueue.push(root); }
            var list = root.querySelectorAll('*');
            var limit = Math.min(list.length, 4000);
            for (var i = 0; i < limit; i++) {
              var el = list[i];
              if (!el.__xhsTinted) { tintQueue.push(el); }
            }
            if (!tintRunning && tintQueue.length) {
              tintRunning = true;
              kick(drainTint);
            }
          }

          function drainTint() {
            var start = window.performance ? performance.now() : Date.now();
            while (tintQueue.length) {
              var el = tintQueue.pop();
              if (el.isConnected && !el.__xhsTinted) { analyzeEl(el); }
              var now = window.performance ? performance.now() : Date.now();
              if (now - start > 6) { break; }
            }
            if (tintQueue.length) {
              kick(drainTint);
            } else {
              tintRunning = false;
            }
          }

          // 主题变了才需要推倒重来：清掉所有行内改写，再整页重扫一遍
          function retint() {
            tinted = tinted.filter(function (el) { return el.isConnected; });
            clearTint();
            tintQueue.length = 0;
            if (!document.documentElement.classList.contains('__xhs-dark')) { return; }
            enqueueTint(document.body);
          }

          // SPA 增量渲染（滚动加载、点赞后重排、切页）：只补新插入的子树
          var pendingRoots = [];
          var pendingSingles = [];
          var tintTimer = null;
          var mo = new MutationObserver(function (muts) {
            if (!document.documentElement.classList.contains('__xhs-dark')) { return; }
            var dirty = false;
            for (var i = 0; i < muts.length; i++) {
              var m = muts[i];
              if (m.type === 'childList') {
                var nodes = m.addedNodes;
                for (var j = 0; j < nodes.length; j++) {
                  if (nodes[j].nodeType === 1) { pendingRoots.push(nodes[j]); dirty = true; }
                }
              } else if (m.type === 'attributes' && m.target && m.target.nodeType === 1) {
                // 类和行内样式变了，说明元素可能刚变成可见或换了配色
                pendingSingles.push(m.target);
                dirty = true;
              }
            }
            if (!dirty || tintTimer) { return; }
            tintTimer = setTimeout(function () {
              tintTimer = null;
              var roots = pendingRoots;
              var singles = pendingSingles;
              pendingRoots = [];
              pendingSingles = [];
              for (var a = 0; a < roots.length && a < 40; a++) {
                if (roots[a].isConnected) { enqueueTint(roots[a]); }
              }
              for (var b = 0; b < singles.length && b < 60; b++) {
                if (singles[b].isConnected && !singles[b].__xhsTinted) {
                  tintQueue.push(singles[b]);
                }
              }
              if (!tintRunning && tintQueue.length) { tintRunning = true; kick(drainTint); }
            }, 250);
          });
          if (document.body) {
            mo.observe(document.body, {
              childList: true,
              subtree: true,
              attributes: true,
              attributeFilter: ['class', 'style']
            });
          }

          // 兜底巡检：懒渲染、CSP 拦截、脚本先于内容执行等情况，
          // MutationObserver 都可能漏。空闲时低频补扫，切片执行不占主线程。
          function idleSweep() {
            if (document.hidden) { return; }
            if (!document.documentElement.classList.contains('__xhs-dark')) { return; }
            enqueueTint(document.body);
          }
          setInterval(function () {
            if (window.requestIdleCallback) {
              requestIdleCallback(idleSweep, { timeout: 2500 });
            } else {
              setTimeout(idleSweep, 600);
            }
          }, 10000);

          // 通知站点重新计算列数。必须合并：resize 是同步派发的，
          // 在 resize 监听里再派发 resize 会无限递归，站点虚拟列表被反复重算，
          // 从笔记详情返回首页时就只剩一张图、几秒后才回魂。
          // 只在侧栏展开/收起这种真正改变内容宽度的时候催一次。
          var relayoutPending = false;
          function scheduleRelayout() {
            if (relayoutPending) { return; }
            relayoutPending = true;
            raf(function () {
              relayoutPending = false;
              window.dispatchEvent(new Event('resize'));
            });
          }

          function apply(cfg) {
            current = cfg;
            var pre = document.getElementById('__xhs_pre__');
            if (pre && pre.parentNode) { pre.parentNode.removeChild(pre); }
            ensureBase();

            var root = document.documentElement;

            for (var i = 0; i < THEME_IDS.length; i++) {
              var id = THEME_IDS[i];
              root.classList.toggle('__xhs-theme-' + id, cfg.theme === id);
            }
            root.classList.toggle('__xhs-themed', cfg.theme !== 'original');

            root.classList.toggle('__xhs-font-custom', !!cfg.fontFamily);
            if (cfg.fontFamily) {
              root.style.setProperty('--xhs-font', cfg.fontFamily);
            } else {
              root.style.removeProperty('--xhs-font');
            }

            root.classList.toggle('__xhs-dark', !!cfg.isDark);
            root.classList.toggle('__xhs-noscrollbar', !!cfg.hideScrollbar);
            root.classList.toggle('__xhs-reduce-motion', !!cfg.reduceMotion);

            root.classList.toggle('__xhs-limited', cfg.maxWidth > 0);
            if (cfg.maxWidth > 0) {
              root.style.setProperty('--xhs-max-width', cfg.maxWidth + 'px');
            } else {
              root.style.removeProperty('--xhs-max-width');
            }

            ensureStyle(CUSTOM_ID, cfg.customCSS || '');

            applySidebar(cfg.hideSidebar);
            hideChannels();
            hideExtras();
            if (cfg.autoFit) { scheduleRelayout(); }

            // 主题换了就整页重涂一遍；懒渲染的区块随后由 MutationObserver
            // 与空闲巡检补，不再额外排三拍全页扫描。
            retint();
          }

          window.__xhsReader = {
            apply: apply,
            toggleSidebar: function (value) {
              if (!current) { return; }
              current.hideSidebar = value;
              applySidebar(value);
              scheduleRelayout();
            }
          };

          ensureBase();
          watchMenu();
          mountCarousel();

          // 多图翻页：在图片区常显一对大号左右按钮。
          // 优先直接调 Swiper 实例翻页，取不到再回退到站点箭头。
          function mountCarousel() {
            var stage = document.querySelector('.xhs-slider-container');
            if (!stage || stage.__xhsNav) { return; }

            var make = function (dir) {
              var btn = document.createElement('button');
              btn.type = 'button';
              btn.className = 'xhs-nav-btn ' + (dir < 0 ? 'prev' : 'next');
              btn.setAttribute('aria-label', dir < 0 ? '上一张' : '下一张');
              btn.innerHTML = '<svg viewBox="0 0 24 24" width="22" height="22" fill="none"' +
                ' stroke="currentColor" stroke-width="2.4" stroke-linecap="round"' +
                ' stroke-linejoin="round"><polyline points="' +
                (dir < 0 ? '15 18 9 12 15 6' : '9 18 15 12 9 6') + '"/></svg>';
              btn.addEventListener('click', function (e) {
                e.preventDefault();
                e.stopPropagation();
                var sw = stage.querySelector('.swiper');
                var inst = sw && (sw.swiper || sw.__swiper__);
                if (inst && typeof inst.slideNext === 'function') {
                  if (dir < 0) { inst.slidePrev(); } else { inst.slideNext(); }
                  return;
                }
                var fallback = document.querySelector('.arrow-controller.' + (dir < 0 ? 'left' : 'right'));
                if (fallback) { fallback.click(); }
              }, true);
              stage.appendChild(btn);
              return btn;
            };

            var nav = { prev: make(-1), next: make(1) };
            stage.__xhsNav = nav;

            var sync = function () {
              var total = stage.querySelectorAll('.pagination-item').length;
              var show = total > 1;
              nav.prev.style.display = show ? 'flex' : 'none';
              nav.next.style.display = show ? 'flex' : 'none';
            };
            new MutationObserver(sync).observe(stage, {
              subtree: true, attributes: true, attributeFilter: ['class']
            });
            sync();
          }

          document.addEventListener('keydown', function (e) {
            if (e.metaKey || e.ctrlKey || e.altKey) { return; }
            var tag = (e.target && e.target.tagName || '').toLowerCase();
            if (tag === 'input' || tag === 'textarea' || (e.target && e.target.isContentEditable)) { return; }
            if (e.key !== 'ArrowLeft' && e.key !== 'ArrowRight') { return; }
            var side = e.key === 'ArrowLeft' ? '.arrow-controller.left' : '.arrow-controller.right';
            var btn = document.querySelector('.xhs-slider-container ' + side);
            if (!btn || String(btn.className).indexOf('forbidden') >= 0) { return; }
            btn.click();
            e.preventDefault();
          }, true);

          // 路由切换即时响应：站点用 history API 改地址，不必等轮询。
          // 只挂一次 pushState / replaceState，60ms 后补一次增量着色。
          (function () {
            var bump = function () {
              setTimeout(function () {
                ensureReadingEntry();
                mountCarousel();
                if (current) { enqueueTint(document.body); }
              }, 60);
            };
            ['pushState', 'replaceState'].forEach(function (k) {
              var orig = history[k];
              history[k] = function () {
                var r = orig.apply(this, arguments);
                bump();
                return r;
              };
            });
            window.addEventListener('popstate', bump);
          })();

          // 兜底：路由变化或信息流容器重建时再补一次（懒渲染、脚本竞态都可能漏）
          var lastFeeds = null;
          setInterval(function () {
            ensureReadingEntry();
            mountCarousel();
            var fc = document.querySelector('.feeds-container');
            if (fc !== lastFeeds) {
              lastFeeds = fc;
              // 只补色，不碰布局：这里再催一次重排会打断站点从详情页返回的过渡
              if (current && fc) { enqueueTint(document.body); }
            }
          }, 3000);
        })();
        """
    }()

    // MARK: - 首屏预着色

    /// 在 documentStart 阶段注入：HTML 一解析出来就是主题底色，
    /// 不再出现「先白一下、didFinish 后再变黑」的闪屏。
    /// 运行时 apply() 会把这个临时样式表摘掉，交回静态样式表接管。
    static func preThemeScript(_ settings: ReadingSettings) -> String {
        guard settings.theme != "original" else { return "" }
        let theme = ReadingThemes.theme(id: settings.theme)
        var css = """
        html, body, #app, .feeds-page, .main-container, .side-bar, .header-container,
        .note-detail-mask, .note-scroller { background-color: \(theme.background) !important;
          background-image: none !important; color: \(theme.textPrimary) !important; }
        .channel-container, .channel-scroll-container { display: none !important; }
        """
        if settings.hideScrollbar {
            css += """
            ::-webkit-scrollbar { width: 0 !important; height: 0 !important; }
            """
        }
        let themeClass = settings.theme == "original" ? "" : "html.classList.add('__xhs-theme-\(settings.theme)');"
        return """
        (function () {
          var d = document;
          var st = d.createElement('style');
          st.id = '__xhs_pre__';
          st.textContent = \(jsString(css));
          (d.head || d.documentElement).appendChild(st);
          var html = d.documentElement;
          html.classList.add('__xhs-themed');
          \(themeClass)
          \(theme.isDark ? "html.classList.add('__xhs-dark');" : "")
        })();
        """
    }

    // MARK: - 设置序列化

    static func settingsJSON(_ settings: ReadingSettings) -> String {
        let dict: [String: Any] = [
            "theme": settings.theme,
            "isDark": ReadingThemes.theme(id: settings.theme).isDark,
            "fontFamily": settings.fontFamily,
            "autoFit": settings.autoFit,
            "maxWidth": settings.maxWidth,
            "hideSidebar": settings.hideSidebar,
            "hideScrollbar": settings.hideScrollbar,
            "reduceMotion": settings.reduceMotion,
            "customCSS": settings.customCSS,
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: dict, options: []),
              let json = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return json
    }

    // MARK: - 工具

    private static func jsString(_ value: String) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: [value], options: []),
              let json = String(data: data, encoding: .utf8) else {
            return "\"\""
        }
        // 去掉外层数组括号，留下字符串字面量
        let trimmed = json.dropFirst().dropLast()
        return String(trimmed)
    }

    private static func jsArray(_ values: [String]) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: values, options: []),
              let json = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return json
    }
}
