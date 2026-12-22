#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
umask 077
suite=/data/adb/modules/kpad_dp_suite
busy(){
 [ -e only/black.request ] || [ -e only/powered ] || [ -e only/voted ]
}
case "$1" in
 toggle) if busy; then set -- both; elif [ -f global.pause ]; then set -- on; else set -- off; fi;;
esac
case "$1" in
 off) touch global.pause; rm -f dim.request black.request;;
 on) if busy || [ -e "$suite/layout.on" ]; then exit 1; fi
     rm -f global.pause;;
 only) sh ./only/start.sh || exit 1;;
 both) rm -f only/black.request;;
 light) rm -f dim.request black.request;;
 dim|black) [ ! -e blanked ] && [ ! -e dark ] && [ -e original ] && [ ! -e global.pause ] && [ -e keys.ready ] && grep -qx connected /sys/class/drm/card0-DP-1/status || exit 1
      touch "$1.request";;
 status) ;;
 *) exit 2;;
esac
enabled=1; active=0; dark=0; key=0; plug=0; blank=0; solo=0; conflict=0
[ -f global.pause ] && enabled=0
[ -e original ] && active=1
[ -e dark ] && dark=1
[ -e keys.ready ] && key=1
grep -qx connected /sys/class/drm/card0-DP-1/status && plug=1
[ -f blanked ] && blank=1
[ -f "$suite/layout.on" ] && conflict=1
# Read measured external timing only. Do not substitute the requested rate.
fb=$(head -14 /proc/mtkfb 2>/dev/null)
hz=0
if [ "$plug" = 1 ] && echo "$fb" | grep -q 'CRTC1 wk active:1'; then
 hz=$(echo "$fb" | awk '/External Display Info/{ext=1} ext && /Resolution = 2560x1440, FPS = /{print $NF;exit}')
 case "$hz" in ''|*[!0-9]*) hz=0;; esac
fi
if busy; then
 solo=3
 if [ -f only/black.request ]; then
  solo=1
  if [ -f only/powered ] && [ -f only/link.ready ] && [ "$plug" = 1 ] &&
     echo "$fb" | grep -q 'CRTC0 wk active:0;  CRTC1 wk active:1'; then solo=2; fi
 fi
fi
echo "$enabled $active $dark $key $plug $blank $solo $hz $conflict"
