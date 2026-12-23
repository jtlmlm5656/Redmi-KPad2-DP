#!/system/bin/sh
# 0 running, 1 stopped, 2 uncertain. Never signal a PID from this file.
pidfile=/data/adb/shushuys/shushuys.pid
exe=/data/adb/leimu/root-shushuys-2.3.6.sh
[ -e "$pidfile" ] || exit 1
[ -f "$pidfile" ] && [ ! -L "$pidfile" ] || exit 2
pid=$(cat "$pidfile") || exit 2
case "$pid" in ""|0|1|*[!0-9]*) exit 2;; esac
[ -d "/proc/$pid" ] || exit 1
grep -q "^State:.*Z" "/proc/$pid/status" && exit 1
[ "$(readlink "/proc/$pid/exe")" = "$exe" ] || exit 2
[ "/proc/$pid/exe" -ef "$exe" ] || exit 2
echo "$pid"
