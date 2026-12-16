#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
sh ./control.sh toggle >/dev/null || exit 1
if [ -e global.pause ]; then echo '已关闭，正在恢复平板布局和亮度'; else echo '已启用，连接 DP 后自动全屏'; fi
