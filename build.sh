#!/bin/bash
#
# 构建 小红书.app
# 用法：./build.sh [--arm64-only]
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="小红书"
BIN_NAME="XHS"
APP="$ROOT/build/$APP_NAME.app"
SDK="$(xcrun --show-sdk-path)"
MIN_MACOS="13.0"

ARM64_ONLY=0
for arg in "$@"; do
  case "$arg" in
    --arm64-only) ARM64_ONLY=1 ;;
  esac
done

echo "==> 清理输出目录"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

SOURCES=("$ROOT"/Sources/*.swift)
echo "==> 编译源文件（${#SOURCES[@]} 个）"

echo "==> 检查注入脚本语法"
swiftc -swift-version 5 -sdk "$SDK" \
  -framework JavaScriptCore \
  -o "$ROOT/build/checkscript" \
  "$ROOT/Sources/ReadingSettings.swift" "$ROOT/Sources/ReaderStyle.swift" \
  "$ROOT/Tools/checkscript.swift"
"$ROOT/build/checkscript"

compile() {
  local arch="$1"
  local out="$2"
  swiftc \
    -O -whole-module-optimization \
    -swift-version 5 \
    -sdk "$SDK" \
    -target "${arch}-apple-macos${MIN_MACOS}" \
    -framework AppKit -framework WebKit -framework SwiftUI \
    -o "$out" \
    "${SOURCES[@]}"
}

if [[ "$ARM64_ONLY" -eq 1 ]]; then
  echo "    -> arm64"
  compile arm64 "$APP/Contents/MacOS/$BIN_NAME"
else
  echo "    -> arm64"
  compile arm64 "$APP/Contents/MacOS/${BIN_NAME}-arm64"
  echo "    -> x86_64"
  compile x86_64 "$APP/Contents/MacOS/${BIN_NAME}-x86_64"
  echo "    -> lipo 合并为通用二进制"
  lipo -create \
    "$APP/Contents/MacOS/${BIN_NAME}-arm64" \
    "$APP/Contents/MacOS/${BIN_NAME}-x86_64" \
    -output "$APP/Contents/MacOS/$BIN_NAME"
  rm -f "$APP/Contents/MacOS/${BIN_NAME}-arm64" "$APP/Contents/MacOS/${BIN_NAME}-x86_64"
fi

echo "==> 写入 Info.plist"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"

if [[ -f "$ROOT/Resources/AppIcon.icns" ]]; then
  echo "==> 写入应用图标"
  cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
fi

echo "==> 清理扩展属性"
xattr -cr "$APP" 2>/dev/null || true

echo "==> Ad-hoc 签名"
codesign --force --sign - "$APP" >/dev/null 2>&1 || echo "    (签名跳过，不影响本机运行)"

SIZE="$(du -sh "$APP" | cut -f1)"
echo ""
echo "✅ 构建完成：$APP"
echo "   体积：$SIZE"
echo "   启动：open \"$APP\""
