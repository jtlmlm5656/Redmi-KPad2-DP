#!/system/bin/sh
cd "${0%/*}" || exit 1
case "$1" in
 only) [ ! -e layout.saved ] && exec sh ./only/start.sh; exit 1;;
 both) rm -f only/black.request; exit $?;;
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
if [ -f only/black.request ]; then
 mode=1
 if [ -f only/powered ] && [ -f only/link.ready ] && [ "$plug" = 1 ] &&
    echo "$fb" | grep -q 'CRTC0 wk active:0;  CRTC1 wk active:1'; then mode=2; a=-; fi
elif [ -f only/powered ] || [ -f only/voted ]; then mode=3
fi
echo "${a:--} $hz $(cat sync/target 2>/dev/null || echo off) $mode $plug $blocked"
cat sync/message 2>/dev/null
exit 0
