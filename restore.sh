#!/bin/sh
# 恢复安装前的 Gizlet 原生前端
set -eu

if [ "$(id -u)" != 0 ]; then
    echo "请用 root 运行：sudo sh restore.sh" >&2
    exit 1
fi

root=$(readlink -f /run/gizlet-ota-launcher 2>/dev/null || true)
[ -n "$root" ] && [ -d "$root" ] || { echo "找不到 /run/gizlet-ota-launcher" >&2; exit 1; }
target="$root/bin/gizlet-launcher"

backup=$(ls -1t "$target".bak-* 2>/dev/null | head -n 1 || true)
[ -n "$backup" ] && [ -f "$backup" ] || { echo "没有找到备份文件 $target.bak-*" >&2; exit 1; }

echo "停止前端服务"
systemctl stop gizlet-session.service 2>/dev/null || true
systemctl stop 'gizlet-volume-keys@event2.service' 2>/dev/null || true
rm -f /run/gizlet-launch

echo "恢复 $backup -> $target"
cp -p "$backup" "$target.new"
sync -f "$target.new" 2>/dev/null || sync
mv -f "$target.new" "$target"
sync

systemctl reset-failed gizlet-session.service 2>/dev/null || true
systemctl start gizlet-session.service
systemctl start 'gizlet-volume-keys@event2.service' 2>/dev/null || true
echo "已恢复：$backup"
sha256sum "$target"
