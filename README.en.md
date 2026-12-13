# XHS for Mac

A Xiaohongshu (RED) reader for macOS: native window, system WebView, 1.2 MB on disk, ~30 MB resident.

> **Unofficial project.** Not affiliated with, authorized by, or endorsed by Xiaohongshu. It only restyles the interface for personal reading — it does not scrape or redistribute any platform content. Please read the [Disclaimer](DISCLAIMER.md).
>
> **非官方项目。** 与小红书官方无关。使用前请阅读[免责声明](DISCLAIMER.md)。

English · [中文](README.md)

---

## Why

The web version of Xiaohongshu works on a Mac, but it isn't pleasant to read: the feed uses fixed column widths, the sidebar eats a wide strip, you can't change the typeface, and the default palette is harsh at night. A browser extension can only reach part of it, and an Electron wrapper costs hundreds of megabytes.

This takes a different route: **load the site in the system's own WKWebView and only override the styling**. No Node, no Chromium, no middle layer.

## Screenshots

![Home in a dark theme](docs/home-dark.png)

![Six themes side by side](docs/themes.png)

## Features

**Reading**

- Column count follows the window width (five columns at 1200 px with the sidebar collapsed); the site re-flows on resize
- Sidebar narrowed to exactly the icon-and-label width; collapsible with `⌘\`
- Custom typeface and size, with separate scaling for body, headings, and secondary text
- Optional maximum content width so lines don't run the full width on a large display
- Multi-image notes get always-visible prev/next buttons on the image area (the site's own pair only appears on hover and is nearly transparent), and the counter in the corner tells you which slide you are on

**Themes**

- 24 palettes, all taken from published theme files rather than invented (see below)
- Each theme carries its own accent color, applied to links, the active channel, the selected tab, buttons, and topic tags
- Dark themes repaint the whole interface by reading each element's **computed** color, not by enumerating class names
- Chromatic elements keep their hue and only lose lightness — pink tags don't turn gray
- Brand red is protected throughout: images, video, canvas, and logo elements are never touched
- A custom CSS box is provided for anything else you want to change

**Other**

- A "back to reading" button (`⌘[`) in the creator center, which the site itself lacks
- An extra "Reading settings…" entry inside the site's own More menu
- Notification and message pages aligned with the home feed instead of being pushed toward the middle of the screen
- `open -a 小红书 <url>` jumps straight to any page

## Download

Skip the command line entirely:

**[Download 1.0.9 (universal — Apple Silicon + Intel)](https://github.com/onepayzk-glitch/xhs-mac/releases/latest)**

Unzip, drag 「小红书.app」 into `/Applications`. It is ad-hoc signed rather than notarized, so the first launch needs **right-click → Open**; if macOS still complains, run `xattr -cr /Applications/小红书.app`.

## Install

```bash
git clone https://github.com/onepayzk-glitch/xhs-mac.git
cd xhs-mac
./install.sh
```

Or without cloning:

```bash
curl -fsSL https://raw.githubusercontent.com/onepayzk-glitch/xhs-mac/main/install.sh | bash
```

The script checks your OS version and toolchain, builds, installs to `~/Applications`, clears the quarantine attribute, and launches. Roughly 20–40 seconds.

**Requires** macOS 13 Ventura or later and the Xcode Command Line Tools (`xcode-select --install`). The app is ad-hoc signed; if macOS refuses the first launch, right-click → Open once.

### Manual build

```bash
./build.sh                 # universal binary (arm64 + x86_64)
./build.sh --arm64-only    # native arch only, about twice as fast
open build/小红书.app
```

## Usage

| Action | Shortcut |
| --- | --- |
| Appearance & reading settings | `⌘,` |
| Collapse / expand sidebar | `⌘\` |
| Back from creator center | `⌘[` |
| Zoom in / out / reset | `⌘+` `⌘-` `⌘0` |
| Scroll to top | `⌘↑` |
| Previous / next image | `←` `→` |
| Back / forward | two-finger swipe |
| Zoom | pinch |

Settings live in `~/Library/Application Support/XHS-Mac/settings.json` and are written atomically, so a hard kill won't lose them.

Uninstall with `./uninstall.sh`, or `--purge` to remove settings too.

## Where the palettes come from

None of the colors were hand-picked; every value is read from a published theme file:

| Source | Themes |
| --- | --- |
| Typora `typora-default-themes` | GitHub, Night, Pixyll, Newsprint, Gothic, Whitey |
| Catppuccin for Obsidian | Mocha, Macchiato, Frappé, Latte |
| Dracula for Obsidian | Dracula |
| Nord for Obsidian | Nord |
| Rosé Pine | Moon, Dawn |
| Tokyo Night (VS Code) | Tokyo Night |
| Gruvbox (official Vim colors) | Gruvbox |
| Long-established standard palettes | Solarized Dark / Light, Monokai, Cobalt, One Dark, Vue Dark / Light |

Each theme supplies six values: background, surface, text, secondary text, border, accent. Adding one means adding a row to a single array in `Sources/ReadingSettings.swift`.

## How it works

In one sentence: **the site is not modified, only its stylesheet is.**

- `Sources/WebViewController.swift` — WKWebView host, navigation policy, external links, memory-pressure handling
- `Sources/ReaderStyle.swift` — the injected CSS and runtime script (layout, theme variables, dark repaint)
- `Sources/ReadingSettings.swift` — theme definitions and settings persistence
- `Sources/SettingsView.swift` — SwiftUI settings panel hosted in AppKit via `NSHostingView`
- `Sources/MainWindowController.swift` — window and titlebar buttons

**Why the feed isn't re-flowed into six columns**: cramming the cards into 5–6 CSS columns looks nicer, but the site's feed is a virtual list — it decides "reached the bottom" from its own absolute coordinates. Once the geometry is overridden the two no longer agree, it believes you are still mid-list, and **it never loads the next page** (measured: stuck at 30 notes all the way down). So layout stays with the site; this project only touches color, type, spacing, and sidebar width.

The hard part of a dark theme isn't the palette; it's that **the site hard-codes colors inside component styles**, so class-based overrides never cover everything. Instead, the runtime walks the DOM, reads each element's real color via `getComputedStyle`, and decides what to change:

- light backgrounds → page background for large areas, surface color for small ones
- chromatic backgrounds → keep hue, lower lightness
- dark text → lighten, preserving hue when the text is colored
- light borders and dark SVG → handled separately

It runs on four triggers: a full scan when settings apply plus three follow-ups (lazy content arrives late), a `MutationObserver` for incremental changes, an idle sweep every 8 seconds, and a rescan on navigation. Details in [DEVELOPMENT.md](DEVELOPMENT.md) (Chinese).

## Known limitations

- macOS only; no Windows or Linux plans
- A site redesign can break the injected styles; maintenance is not guaranteed
- The notification column is fixed at 730 px — the empty space on the right is intentional, since very wide notification rows read badly
- The dark repaint covers ~5000 nodes on the home feed at 60–120 ms per pass, and only runs when switching themes or navigating
- No downloading, no offline mode, no multi-account support

## License

Code is MIT. It covers **no** third-party trademarks, logos, content, or services. See [LICENSE](LICENSE) and [DISCLAIMER.md](DISCLAIMER.md).
