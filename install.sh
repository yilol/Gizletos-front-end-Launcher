#!/bin/sh
# SwitOS 风格 Gizlet 前端安装脚本（R36S / Gizlet OS / aarch64）
set -eu

if [ "$(id -u)" != 0 ]; then
    echo "请用 root 运行：sudo sh install.sh" >&2
    exit 1
fi
if [ "$(uname -m)" != "aarch64" ]; then
    echo "此包只支持 aarch64 掌机（R36S）" >&2
    exit 1
fi

here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
new="$here/gizlet-launcher"
[ -f "$new" ] || { echo "缺少 gizlet-launcher 文件" >&2; exit 1; }

root=$(readlink -f /run/gizlet-ota-launcher 2>/dev/null || true)
[ -n "$root" ] && [ -d "$root" ] || { echo "找不到 /run/gizlet-ota-launcher，系统可能不是 Gizlet OS" >&2; exit 1; }
target="$root/bin/gizlet-launcher"
[ -f "$target" ] || { echo "找不到当前启动文件：$target" >&2; exit 1; }

stamp=$(date +%Y%m%d-%H%M%S)
backup="$target.bak-$stamp"

echo "[1/5] 停止前端服务"
systemctl stop gizlet-session.service 2>/dev/null || true
systemctl stop 'gizlet-volume-keys@event2.service' 2>/dev/null || true
rm -f /run/gizlet-launch

echo "[2/5] 备份当前前端 -> $backup"
cp -p "$target" "$backup"

echo "[3/5] 安装新前端"
install -m 0755 "$new" "$target.new"
sync -f "$target.new" 2>/dev/null || sync
mv -f "$target.new" "$target"
sync

echo "[4/5] 启动前端"
systemctl reset-failed gizlet-session.service 2>/dev/null || true
if ! systemctl start gizlet-session.service; then
    echo "启动失败，自动回滚" >&2
    cp -p "$backup" "$target"
    sync
    systemctl start gizlet-session.service 2>/dev/null || true
    exit 1
fi
systemctl start 'gizlet-volume-keys@event2.service' 2>/dev/null || true

echo "[5/5] 完成"
sha256sum "$target"
echo "恢复旧版：sh restore.sh"
