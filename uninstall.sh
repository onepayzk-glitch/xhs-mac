#!/usr/bin/env bash
#
# 小红书 Mac 客户端 · 卸载
#
#   ./uninstall.sh            删除应用
#   ./uninstall.sh --purge    连本机设置一起删除
#
set -euo pipefail

APP_DIR="${XHS_APP_DIR:-$HOME/Applications}"
APP="$APP_DIR/小红书.app"
SETTINGS="$HOME/Library/Application Support/XHS-Mac"

for p in $(pgrep -f "MacOS/XHS" 2>/dev/null || true); do kill -9 "$p" 2>/dev/null || true; done
sleep 1

if [ -d "$APP" ]; then
  rm -rf "$APP"
  echo "已删除 $APP"
else
  echo "未找到 $APP，跳过。"
fi

if [ "${1:-}" = "--purge" ]; then
  if [ -d "$SETTINGS" ]; then
    rm -rf "$SETTINGS"
    echo "已删除本机设置 $SETTINGS"
  fi
  echo "已清除。登录状态随应用一起消失，重新安装需要重新登录。"
else
  echo "本机设置保留在 $SETTINGS（加 --purge 可一并删除）。"
fi
