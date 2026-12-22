#!/system/bin/sh
cd "${0%/*}" || exit 1
umask 077
[ "$(getprop ro.product.device)" = yili ] &&
[ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || exit 1
rate=/sys/module/mtk_mmdvfs_debug/parameters/ap_set_rate
vote(){ grep -q " dis mux:5 .*force:255 vote:$1$" /proc/mmdvfs/mmdvfs_opp; }
cleanup(){
 trap '' INT TERM HUP
 if [ -n "$linkpid" ]; then kill "$linkpid" 2>/dev/null; wait "$linkpid" 2>/dev/null; fi
 rm -f link.ready
 if [ -f powered ]; then
  ./panel 2 && cmd display power-reset 0 && rm -f powered
  sleep 1
  sh ./relight.sh
 fi
 if [ -f voted ]; then
  if vote 3; then echo '5 255' >"$rate" && rm -f voted; else rm -f voted; fi
 fi
 [ -z "$keys" ] || kill "$keys" 2>/dev/null
 rm -f black.request keys.ready
}
ready(){
 [ -f black.request ] && [ -f keys.ready ] && kill -0 "$keys" &&
 [ ! -e ../disable ] && [ ! -e ../remove ] && [ -e ../global.pause ] &&
 [ ! -e /data/adb/modules/kpad_dp_suite/layout.on ] &&
 grep -qx connected /sys/class/drm/card0-DP-1/status &&
 cmd display get-displays | awk '/^Display id 0: .*real 3008 x 1880/{a=1} /type EXTERNAL/ && /state ON/ && /real 2560 x 1440/{b++} END{exit !(a&&b==1)}' &&
 dumpsys window policy | grep -q 'showing=false'
}
chmod 755 ./panel ./dpwatch || { rm -f black.request; exit 1; }
if [ "$1" = recover ] || [ -f powered ] || [ -f voted ]; then cleanup; exit; fi
sh ../keys.sh only 9>&- &
keys=$!
trap cleanup EXIT
trap 'exit 1' INT TERM HUP
sleep 1
# Keep the original logical display and input coordinates for shushu.
ready && vote 255 && ./panel '?' || exit 1
# Do not mix the panel-only path with physical primary remapping.
[ ! -f /data/adb/modules/kpad_primary_lab/request ] || exit 1
cmd device_state print-states-simple | grep -qx 0 || exit 1
dumpsys display | grep -A1 '^    mDisplayId=0$' | grep -F '(local:4627039422300187648)' >/dev/null || exit 1
[ ! -f /data/adb/modules/kpad_dp_suite/layout.on ] || exit 1
rm -f link.ready
./dpwatch "$$" &
linkpid=$!
sleep 0.1
[ -f link.ready ] && kill -0 "$linkpid" || exit 1
dumpsys SurfaceFlinger --display-id | grep -q 'Display 4627039422300187648 .*MTKDEV' || exit 1
touch voted && echo '5 3' >"$rate" || exit 1
sleep 1
ready && vote 3 || exit 1
touch powered && ./panel 0 || exit 1
sleep 0.35
while [ -f link.ready ] && kill -0 "$linkpid" && ready && vote 3 && head -14 /proc/mtkfb | grep -q 'CRTC0 wk active:0;  CRTC1 wk active:1'; do
 sleep 1 &
 wait $!
done
