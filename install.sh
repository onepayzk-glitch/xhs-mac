#!/usr/bin/env bash
#
# 小红书 Mac 客户端 · 一键安装
#
#   ./install.sh                       从当前目录构建并安装
#   curl -fsSL <raw-url>/install.sh | bash   自动克隆仓库后构建安装
#
# 可选环境变量：
#   XHS_REPO_URL  仓库地址（curl | bash 模式下用）
#   XHS_APP_DIR   安装位置，默认 ~/Applications
#   XHS_ARM_ONLY  设为 1 只编译 arm64，构建更快（Apple Silicon 本机用）
#
set -euo pipefail

REPO_URL="${XHS_REPO_URL:-https://github.com/onepayzk-glitch/xhs-mac.git}"
APP_DIR="${XHS_APP_DIR:-$HOME/Applications}"
APP_NAME="小红书"
BIN_NAME="XHS"

C_RESET='\033[0m'; C_DIM='\033[2m'; C_RED='\033[31m'
C_GREEN='\033[32m'; C_YELLOW='\033[33m'; C_BOLD='\033[1m'

say()  { printf "%b\n" "$*"; }
ok()   { printf "%b\n" "${C_GREEN}✓${C_RESET} $*"; }
warn() { printf "%b\n" "${C_YELLOW}!${C_RESET} $*"; }
die()  { printf "%b\n" "${C_RED}✗${C_RESET} $*" >&2; exit 1; }

trap 'die "安装中断。若已装过旧版本，可在「应用程序」里手动删除后重试。"' ERR

say ""
say "${C_BOLD}小红书 Mac 客户端${C_RESET} ${C_DIM}· 非官方，仅供个人阅读使用${C_RESET}"
say "${C_DIM}——————————————————————————————${C_RESET}"

# ---------- 1. 系统检查 ----------

[ "$(uname -s)" = "Darwin" ] || die "只支持 macOS。"

MACOS_MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
if [ "$MACOS_MAJOR" -lt 13 ]; then
  die "需要 macOS 13 (Ventura) 或更新版本，当前是 $(sw_vers -productVersion)。"
fi
ok "系统 macOS $(sw_vers -productVersion)"

if ! xcode-select -p >/dev/null 2>&1; then
  warn "缺少命令行工具（Command Line Tools），这是编译必需的。"
  say "  正在唤起安装窗口，装完后再运行一次本脚本。"
  say "  也可以手动执行： xcode-select --install"
  xcode-select --install >/dev/null 2>&1 || true
  die "请等待安装完成，然后重新运行。"
fi
ok "编译工具链就绪"

command -v swiftc >/dev/null 2>&1 || die "找不到 swiftc，请确认命令行工具安装完整。"

# ---------- 2. 定位源码 ----------

SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

SRC_DIR=""
if [ -n "$SCRIPT_DIR" ] && [ -d "$SCRIPT_DIR/Sources" ] && [ -f "$SCRIPT_DIR/build.sh" ]; then
  SRC_DIR="$SCRIPT_DIR"
else
  say "${C_DIM}当前不在源码目录，克隆仓库…${C_RESET}"
  command -v git >/dev/null 2>&1 || die "找不到 git，请先安装命令行工具。"
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  git clone --depth 1 "$REPO_URL" "$TMP_DIR/src" >/dev/null 2>&1 \
    || die "克隆失败：$REPO_URL"
  SRC_DIR="$TMP_DIR/src"
fi
ok "源码目录 $SRC_DIR"

# ---------- 3. 构建 ----------

cd "$SRC_DIR"
chmod +x ./build.sh

BUILD_ARGS=()
if [ "${XHS_ARM_ONLY:-0}" = "1" ] && [ "$(uname -m)" = "arm64" ]; then
  BUILD_ARGS+=("--arm64-only")
fi

say "${C_DIM}开始编译（首次约 20–40 秒）…${C_RESET}"
./build.sh "${BUILD_ARGS[@]:-}" >/tmp/xhs-build.log 2>&1 || {
  say ""
  tail -20 /tmp/xhs-build.log
  die "编译失败，完整日志：/tmp/xhs-build.log"
}
APP_SRC="$SRC_DIR/build/$APP_NAME.app"
[ -d "$APP_SRC" ] || die "编译产物缺失：$APP_SRC"
ok "编译完成（$(du -sh "$APP_SRC" | cut -f1)）"

# ---------- 4. 安装 ----------

mkdir -p "$APP_DIR"
for pid in $(pgrep -f "MacOS/$BIN_NAME" 2>/dev/null || true); do
  kill -9 "$pid" 2>/dev/null || true
done
sleep 1

rm -rf "${APP_DIR:?}/$APP_NAME.app"
cp -R "$APP_SRC" "$APP_DIR/"
xattr -cr "$APP_DIR/$APP_NAME.app" 2>/dev/null || true
codesign --force --sign - "$APP_DIR/$APP_NAME.app" >/dev/null 2>&1 || true
ok "已安装到 $APP_DIR/$APP_NAME.app"

if [ "$(xattr -p com.apple.quarantine "$APP_DIR/$APP_NAME.app" 2>/dev/null || echo none)" != "none" ]; then
  warn "仍带隔离属性，首次打开可能需要右键 →「打开」。"
fi

# ---------- 5. 启动 ----------

open "$APP_DIR/$APP_NAME.app"
sleep 2

say ""
say "${C_GREEN}${C_BOLD}装好了。${C_RESET}"
say ""
say "  ${C_DIM}快捷操作${C_RESET}"
say "    ⌘ ,        外观与阅读设置"
say "    ⌘ \\        收起 / 展开侧栏"
say "    ⌘ [        从创作者中心返回阅读页"
say "    双指左右滑动  前进 / 后退"
say "    捏合        缩放页面"
say ""
say "  ${C_DIM}卸载${C_RESET}   ./uninstall.sh"
say "  ${C_DIM}免责${C_RESET}   非官方客户端，与小红书官方无关，详见 DISCLAIMER.md"
say ""
