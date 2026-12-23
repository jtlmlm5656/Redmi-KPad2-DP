#!/system/bin/sh
cd "${0%/*}" || exit 1
case "$1" in
 only)
  [ ! -e layout.saved ] && [ ! -e layout.on ] || exit 1
  [ ! -e primary/request ] && [ ! -e primary/black.request ] || exit 1
  result=$(sh ./primary/trial.sh 2>&1) || { echo "$result"; exit 1; }
  nohup sh -c 'sh ./primary/launch.sh 2>&1 | cat >primary/session.log' </dev/null >/dev/null 2>&1 &
  exit 0;;
 both) rm -f primary/black.request; exit $?;;
 status) ;;
 *) exit 2;;
esac
plug=0; blocked=0; mode=0; hz=-
grep -qx connected /sys/class/drm/card0-DP-1/status && plug=1
if [ -e layout.on ] || [ -e layout.saved ]; then blocked=1; fi
fb=$(head -14 /proc/mtkfb)
a=$(echo "$fb" | awk '/^FPS = /{gsub(/,/,"",$3); print $3;exit}')
if [ "$plug" = 1 ] && echo "$fb" | grep -q 'CRTC1 wk active:1'; then
 hz=$(echo "$fb" | awk '/External Display Info/{ext=1} ext && /Resolution = .*FPS = /{print $NF;exit}')
 case "$hz" in ''|*[!0-9]*) hz=-;; esac
fi
if [ -f primary/black.request ]; then
 mode=1
 if [ -f primary/session.active ] && [ "$plug" = 1 ] &&
    [ "$(cmd device_state print-state)" = 1 ] &&
    echo "$fb" | grep -q 'CRTC0 wk active:0;  CRTC1 wk active:1'; then mode=2; a=-; fi
elif [ -f primary/request ]; then mode=3
fi
if [ "$mode" = 0 ]; then
 [ "$(cat sync/target 2>/dev/null)" = 165 ] || blocked=1
 if [ -f primary/dp_override ] ||
    ! cmd device_state print-states-simple | tr -d " " | tr "," "\n" | grep -qx 1 ||
    ! sha256sum /system/framework/services.jar | grep -q ^31d41ccfb00ad1441e524ff26ac2944a650765e73ba6601d08c8d4991088abd3; then blocked=1; fi
fi
echo "${a:--} $hz $(cat sync/target 2>/dev/null || echo off) $mode $plug $blocked"
cat sync/message 2>/dev/null
exit 0
