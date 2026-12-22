#!/system/bin/sh
cd "${0%/*}" || exit 1
umask 077
while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 2; done
release() {
 [ -f game120.active ] || return 0
 val=$(settings get system min_refresh_rate) || return 1
 if [ "$val" = 120 ]; then settings delete system min_refresh_rate >/dev/null || return 1; fi
 rm -f game120.active
 date >game120.released
}
eligible() {
 [ "$(cat sync/target 2>/dev/null)" = off ] && [ ! -f sync/saved ] &&
 grep -qx connected /sys/class/drm/card0-DP-1/status &&
 dumpsys activity activities | grep -q 'topResumedActivity=.* u0 com.tencent.tmgp.dfm/' &&
 [ "$(settings get system peak_refresh_rate)" = 120 ] &&
 [ "$(settings get global low_power)" != 1 ]
}
trap 'exit 0' TERM INT
trap 'release; rm -f game120.pid' EXIT
echo $$ >game120.pid
release
while [ ! -f disable ] && [ ! -f remove ] && [ ! -f game120.pause ]; do
 if eligible; then
  if [ ! -f game120.active ] && [ "$(settings get system min_refresh_rate)" = null ]; then
   date >game120.active && settings put system min_refresh_rate 120
  fi
 else
  release
 fi
 sleep 2
done
