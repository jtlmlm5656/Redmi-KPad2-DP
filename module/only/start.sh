#!/system/bin/sh
cd "${0%/*}" || exit 1
umask 077
{
 flock -n 9 || exit 1
 [ -f ../global.pause ] && [ ! -e ../original ] && [ ! -e ../disable ] &&
 [ ! -e ../remove ] && [ ! -e ../blanked ] && [ ! -e ../dark ] &&
 [ ! -e /data/adb/modules/kpad_dp_suite/layout.on ] &&
 [ ! -e /data/adb/modules/kpad_primary_lab/request ] &&
 [ ! -e /data/adb/modules/kpad_only/black.request ] &&
 [ "$(cmd device_state print-states-simple)" = 0 ] &&
 grep -qx connected /sys/class/drm/card0-DP-1/status || exit 1
 rm -f keys.ready global.pause
 touch black.request || exit 1
 nohup sh ./watch.sh </dev/null >/dev/null 2>&1 &
} 9>lock
