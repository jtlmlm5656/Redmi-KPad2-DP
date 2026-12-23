#!/system/bin/sh
# 0 running, 1 stopped, 2 uncertain. Never signal an unrelated PID.
cd "${0%/*}" || exit 2
. ./mapper-config.sh
mapper_reload_enabled || exit 1
mapper_load || exit 2
pidfile=/data/adb/shushuys/shushuys.pid
exe=$mapper_executable
[ -e "$pidfile" ] || exit 1
[ -f "$pidfile" ] && [ ! -L "$pidfile" ] || exit 2
pid=$(cat "$pidfile") || exit 2
case "$pid" in ""|0|1|*[!0-9]*) exit 2;; esac
[ -d "/proc/$pid" ] || exit 1
grep -q "^State:.*Z" "/proc/$pid/status" && exit 1
[ "/proc/$pid/exe" -ef "$exe" ] || exit 2
echo "$pid"
