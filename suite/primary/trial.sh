#!/system/bin/sh
# Temporary test only. No writes to display XML or system partitions.
set -u
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
[ ! -e ../disable ] && [ ! -e ../remove ] || exit 1
panel=4627039422300187648
dp=4639175559211316225
fail(){ echo "BLOCKED: $*" >&2; exit 1; }
linked(){
 grep -qx connected /sys/class/drm/card0-DP-1/status &&
 dumpsys SurfaceFlinger --display-id | grep -q "^Display $dp "
}
geometry(){
 cmd display get-displays | grep '^Display id 0:' | grep -q 'real 3008 x 1880,' &&
 dumpsys input | awk '
 /^  Device [0-9]+:/ {touch=($0~/NVTCapacitiveTouchScreen$/)}
 touch && /Viewport .*displayId=0, .*orientation=3, densityDpi=450 .*logicalFrame=\[0, 0, 3008, 1880\].*isActive=\[1\]/ {view=1}
 touch && /X ymix: 0.000/ {x=1}
 touch && /Y xmix: 0.000/ {y=1}
 /FocusedDisplayId: 0$/ {focus=1}
 END{exit !(view&&x&&y&&focus)}'
}
layout(){
 dumpsys display | grep -F "$1" | awk -v first="$2" -v second="$3" -v status="$4" '
 function matchDevice(id,state,address,   pattern){
  pattern="dispId: "id"\\("state"\\)[^}]*StablePhysical\\{id="address","
  return $0 ~ pattern
 }
 matchDevice(0,"ON",first) && matchDevice("[1-9][0-9]*",status,second){found=1}
 END{exit !found}'
}
restored(){
 cmd device_state state | grep -q 'identifier=0,' &&
 dumpsys display | grep -F "mPrimaryDisplayDevice=内置屏幕(local:$panel)" >/dev/null
}
[ "$(getprop ro.product.device)" = yili ] &&
 [ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || fail build
sha256sum /system/framework/services.jar | grep -q ^31d41ccfb00ad1441e524ff26ac2944a650765e73ba6601d08c8d4991088abd3 || fail framework
suite=/data/adb/modules/kpad_dp_suite
[ -d "$suite/only" ] && [ ! -f "$suite/disable" ] && [ ! -f "$suite/remove" ] || fail suite
for f in layout.on layout.saved only/black.request only/powered only/voted sync/refresh; do
 [ ! -e "$suite/$f" ] || fail "$f"
done
[ "$(cat "$suite/sync/target")" = 165 ] || fail target
head -14 /proc/mtkfb | grep -q 'Resolution = 2560x1440, FPS = 165$' || fail timing
dumpsys window policy | grep -q 'showing=false' || fail locked
[ "$(wm user-rotation)" = free ] && [ "$(settings get system accelerometer_rotation)" = 1 ] || fail rotation
linked && geometry && restored || fail baseline
dumpsys device_state | grep -q 'mOverrideState=Optional.empty' || fail override
if [ "${1:-}" = baseline ]; then echo BASELINE_OK; exit; fi
cmd device_state print-states-simple | tr -d " " | tr ',' '\n' | grep -qx 1 || fail 'device state 1 unavailable'
layout 'state(0):' "$panel" "$dp" ON || fail 'no recovery layout'
layout 'state(1):' "$dp" "$panel" OFF || fail 'no swap layout'
[ ! -e /data/adb/modules/kpad_only/powered ] || fail 'exit v0.2 first'
echo READY
