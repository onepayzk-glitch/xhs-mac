//
//  WebScripts.swift
//
//  注入网页的 CSS / JS。只做「视觉打磨」与「无侵入增强」，
//  不修改小红书自身业务逻辑，避免触发风控或破坏页面。
//

import Foundation

enum WebScripts {

    /// 完整 Safari UA。WKWebView 默认 UA 缺少 `Version/... Safari/...` 片段，
    /// 部分站点会把它当成非标准浏览器并降级渲染，补齐后兼容性更好。
    static let userAgent = macUserAgent

    static let macUserAgent = """
    Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Safari/605.1.15
    """

    /// iPad 标识：站点会返回移动版布局，开放消息中心等 Web 桌面版没有的入口。
    static let iPadUserAgent = """
    Mozilla/5.0 (iPad; CPU OS 18_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Mobile/15E148 Safari/604.1
    """

    /// iPhone 标识：最完整的移动版，窄窗口下排布更紧凑。
    static let iPhoneUserAgent = """
    Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Mobile/15E148 Safari/604.1
    """

    static let bootstrap: String = """
    (function () {
      if (window.__xhsMacBootstrap) { return; }
      window.__xhsMacBootstrap = true;

      var STYLE_ID = '__xhs_mac_style__';

      var CSS = [
        '::-webkit-scrollbar { width: 9px; height: 9px; }',
        '::-webkit-scrollbar-track { background: transparent; }',
        '::-webkit-scrollbar-thumb {',
        '  background-color: rgba(128,128,136,0.28);',
        '  border-radius: 5px;',
        '  border: 2px solid transparent;',
        '  background-clip: content-box;',
        '}',
        '::-webkit-scrollbar-thumb:hover { background-color: rgba(128,128,136,0.55); }',
        '::-webkit-scrollbar-corner { background: transparent; }',
        'html { -webkit-font-smoothing: antialiased; text-rendering: optimizeLegibility; }',
        'img, video, canvas { -webkit-user-drag: none; }',
        '@media (prefers-reduced-motion: reduce) {',
        '  * { animation-duration: 0.01ms !important; transition-duration: 0.01ms !important; }',
        '}'
      ].join('\\n');

      function injectStyle() {
        if (!document.documentElement) { return; }
        if (document.getElementById(STYLE_ID)) { return; }
        var style = document.createElement('style');
        style.id = STYLE_ID;
        style.textContent = CSS;
        (document.head || document.documentElement).appendChild(style);
      }

      injectStyle();

      // SPA 切换路由时 <head> 可能被重建，低频守护即可。
      try {
        new MutationObserver(injectStyle).observe(document.documentElement, {
          childList: true
        });
      } catch (e) { /* 忽略 */ }
    })();
    """

    /// 在窗口最小化时暂停媒体，减少后台内存与功耗占用。
    static let pauseMedia = """
    (function () {
      try {
        document.querySelectorAll('video, audio').forEach(function (el) {
          try { el.pause(); } catch (e) {}
        });
      } catch (e) {}
    })();
    """

    /// 轮询导航栏未读红点，回传给原生侧设置 Dock 角标。
    /// 只统计尺寸很小的红点元素，避免把卡片角标、图片徽章误算进去。
    static let badgeScript = """
    (function () {
      if (window.__xhsBadgeTimer) { return; }

      function scan() {
        var scope = document.querySelector('.side-bar');
        if (!scope) { return; }

        var total = 0;
        var nodes = scope.querySelectorAll(
          '.red-dot, .reds-dot, .badge, [class*="red-dot"], [class*="unread"]'
        );

        for (var i = 0; i < nodes.length; i++) {
          var el = nodes[i];
          var rect = el.getBoundingClientRect();
          if (rect.width <= 0 || rect.height <= 0) { continue; }
          if (rect.width > 48 || rect.height > 48) { continue; }
          var value = parseInt((el.textContent || '').trim(), 10);
          total += isNaN(value) ? 1 : value;
        }

        try {
          window.webkit.messageHandlers.xhsBadge.postMessage(total);
        } catch (e) {}
      }

      window.__xhsBadgeTimer = setInterval(scan, 5000);
      setTimeout(scan, 3000);
    })();
    """
}
