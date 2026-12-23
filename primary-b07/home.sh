#!/system/bin/sh
cd "${0%/*}" || exit 1
server=$(pidof system_server) || exit 1
trap 'if [ -n "$reader" ]; then kill "$reader" 2>/dev/null; fi' EXIT
trap 'exit' TERM INT HUP
# Discard the filtered event. No log buffer is saved.
while [ -f request ] && [ -f black.request ]; do
 logcat -b system -b main --pid="$server" -T "$(date '+%m-%d %H:%M:%S.%3N')" -m 1 -e 'before go to home|com.miui.launch_home_from_hotkey' -s MiuiInputKeyEventLog:E ActivityManagerServiceImpl:W >/dev/null &
 reader=$!
 wait "$reader" || exit 1
 reader=
 sleep 0.16
 sh ./desktop.sh
done
