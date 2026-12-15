#!/bin/sh
# 从 GitHub Release 下载并安装 Gizlet SwitOS 前端。
# 用法：sh update-from-github.sh
set -eu

URL="https://github.com/yilol/Gizletos-front-end-Launcher/releases/latest/download/gizlet-switos-r36s-v1.0.1.zip"

if [ "$(id -u)" != 0 ]; then
    echo "请用 root 运行：sudo sh update-from-github.sh" >&2
    exit 1
fi
if [ "$(uname -m)" != "aarch64" ]; then
    echo "此脚本只支持 aarch64 掌机（R36S）" >&2
    exit 1
fi

tmp=$(mktemp -d /tmp/gizlet-switos-update.XXXXXX)
trap 'rm -rf "$tmp"' EXIT INT TERM

echo "[1/4] 下载 Release 安装包"
if command -v curl >/dev/null 2>&1; then
    curl -fL --retry 3 -o "$tmp/pkg.zip" "$URL"
elif command -v wget >/dev/null 2>&1; then
    wget -O "$tmp/pkg.zip" "$URL"
else
    echo "找不到 curl 或 wget" >&2
    exit 1
fi

echo "[2/4] 解压"
if command -v unzip >/dev/null 2>&1; then
    unzip -q "$tmp/pkg.zip" -d "$tmp/pkg"
else
    busybox unzip "$tmp/pkg.zip" -d "$tmp/pkg"
fi

install_script=$(find "$tmp/pkg" -name install.sh -print -quit)
[ -n "$install_script" ] || { echo "压缩包里没有 install.sh" >&2; exit 1; }
pkgdir=$(dirname "$install_script")

echo "[3/4] 校验 SHA256"
if [ -f "$pkgdir/SHA256SUMS" ]; then
    (cd "$pkgdir" && sha256sum -c SHA256SUMS)
fi

echo "[4/4] 安装"
cd "$pkgdir"
sh install.sh
