#!/system/bin/sh
cd "${0%/*}" || exit 1
umask 077
d=4d66f665abaf83d5d35852472ba90bd54ccd79ae
aliasdev=/dev/input/kp_trial_touch
ext=local:4639175559211316225
isdp(){
 dumpsys display | grep -A1 '^    mDisplayId=0$' | grep -F "($ext)" >/dev/null
}
touchinfo(){
 dumpsys input | awk '/^  Device [0-9]+:/{ok=($0~/NVTCapacitiveTouchScreen$/)} ok{print}'
}
identity(){
 service call input 17 s16 "$d" i32 0 | grep '0x000000' | cut -d"'" -f1 | tr -d ' \r\n' | grep -qx '0x00000000:00000000000000013f800000000000000x00000010:00000000000000003f80000000000000'
}
external_id(){
 dumpsys display | awk '/^    mDisplayId=/{split($0,a,"=")} /^    mPrimaryDisplayDevice=.*local:4639175559211316225\)/ && a[2] ~ /^[1-9][0-9]*$/ {print a[2];exit}'
}
clear_external(){
 [ -f dp_override ] || return 0
 local id
 id=$(external_id)
 [ -n "$id" ] || return 1
 case "$(wm size -d "$id")" in *"Override size: 3008x1880"*) wm size reset -d "$id" || return 1;; esac
 case "$(wm density -d "$id")" in *"Override density: 450"*) wm density 218 -d "$id" || return 1;; esac
 [ "$(wm size -d "$id")" = "Physical size: 2560x1440" ] &&
 [ "$(wm density -d "$id")" = "Physical density: 218" ] && rm -f dp_override
}
internal(){
 cmd device_state state | grep -q 'identifier=0,' &&
 dumpsys display | grep -A1 '^    mDisplayId=0$' | grep -Fq '(local:4627039422300187648)'
}
restore(){
 { flock -n 0 || return 1; recover; } <recovery.lock
}
recover(){
 trap '' HUP TERM INT
 [ -f request ] || return 0
 if [ -n "${linkpid:-}" ]; then wait "$linkpid" 2>/dev/null; fi
 had_mapper=0
 [ -f mapping.started ] && had_mapper=1
 rm -f link.ready session.active mapping.ready mapping.started
 # Return logical 0 to the panel before touching any WindowManager overrides.
 cmd device_state state reset
 if [ -n "${homepid:-}" ]; then kill "$homepid" 2>/dev/null; fi
 if [ -f restore_blur ]; then
  if [ "$(settings get secure background_blur_enable)" = 0 ]; then
   settings put secure background_blur_enable 1 && rm -f restore_blur
  else
   rm -f restore_blur
  fi
 fi
 d=43582a7160fa21f5995b270a5d9edefe111647f7
 if [ -f calibration ]; then
  service call input 18 s16 "$d" i32 0 i32 1 f 1 f 0 f 0 f 0 f 1 f 0
  identity && rm -f calibration
 fi
 if [ -f route ]; then service call input 57 s16 "$d" && rm -f route; fi
 if [ -f linked_touch ]; then
  if [ "$aliasdev" -ef /dev/input/event4 ]; then rm -f "$aliasdev"; fi
  rm -f linked_touch
 fi
 if [ -f wide ]; then ./axis reset && rm -f wide; fi
 d=4d66f665abaf83d5d35852472ba90bd54ccd79ae
 retries=10
 while ! internal && [ "$retries" -gt 0 ]; do
  sleep 0.2
  retries=$((retries-1))
 done
 if internal; then
  for attempt in 1 2 3 4; do
   grep -qx connected /sys/class/drm/card0-DP-1/status || break
   clear_external && break
   sleep 0.5
  done
  [ ! -f dp_override ] || echo DP_RESET_PENDING
 fi
 if [ -f changed ] && internal; then
  case "$(wm size)" in *"Override size: 3008x1880"*) wm size reset;; esac
  case "$(wm density)" in *"Override density: 450"*) wm density reset;; esac
  if read -r rotation <saved.rotation; then
   case "$rotation" in 0|1|2|3) wm user-rotation lock "$rotation"; wm user-rotation free;; esac
  fi
  sh ./refresh-ui.sh pulse || echo UI_REFRESH_FAILED
 fi
 if [ -f voted ]; then
  if grep -q ' dis mux:5 .*force:255 vote:3$' /proc/mmdvfs/mmdvfs_opp; then
   echo '5 255' >/sys/module/mtk_mmdvfs_debug/parameters/ap_set_rate && rm -f voted
  else rm -f voted; fi
 fi
 sleep 1
 if internal &&
  [ "$(settings get global display_size_forced)" = "$(cat saved.size)" ] &&
  [ "$(settings get secure display_density_forced)" = "$(cat saved.density)" ] &&
  [ ! -f calibration ] && [ ! -f route ] && [ ! -f restore_blur ] && [ ! -f voted ] && [ ! -f wide ] && identity &&
  touchinfo | grep -q 'Viewport INTERNAL: displayId=0,' &&
  [ "$(wm size)" = 'Physical size: 1880x3008' ] && [ "$(wm density)" = 'Physical density: 450' ] &&
  [ "$(wm user-rotation)" = free ]; then
  rm -f request changed heartbeat saved.rotation black.request
  if [ "$had_mapper" = 1 ]; then sh ./reload-mapping.sh || echo MAPPING_RELOAD_FAILED; fi
  if [ -f dp_override ]; then
   nohup sh ./session.sh reconnect 7>&- 8>&- </dev/null >/dev/null 2>&1 &
   echo PANEL_RESTORED_DP_PENDING
  else echo RESTORED; fi
 else echo CHECK_RECOVERY; return 1; fi
}
case "${1:-}" in
 reconnect)
  {
   flock -n 0 <&9 || exit 0
   while [ -f dp_override ] && [ ! -e ../disable ] && [ ! -e ../remove ]; do
    [ ! -f request ] || exit 0
    if grep -qx connected /sys/class/drm/card0-DP-1/status; then
     sh ./session.sh cleanup && exit 0
    fi
    sleep 2
   done
  } 9>reconnect.lock
  exit 0;;
 cleanup)
  {
   flock -n 7 || exit 1
   [ ! -f request ] && [ ! -f black.request ] && internal || exit 1
   [ ! -f ../layout.on ] && [ ! -f ../layout.saved ] || exit 1
   clear_external
  } 7>../only/lock
  exit $?;;
 reset) restore; exit $?;;
 guard) sleep 5
  while true; do
   read -r now rest </proc/uptime
   read -r beat <heartbeat || break
   [ $(( ${now%%.*} - beat )) -lt 14 ] || break
   [ -f request ] || exit 0
   [ -f black.request ] && [ ! -f ../disable ] && [ ! -f ../remove ] && grep -qx connected /sys/class/drm/card0-DP-1/status && kill -0 "$2" 2>/dev/null || break
   sleep 1
  done
  rm -f black.request
  sleep 4
  restore; exit $?;;
 probe|test|run) ;;
 *) exit 2;;
esac
set -e
{
flock -n 7 || exit 1
{
flock -n 8 || exit 1
touch recovery.lock
[ ! -e request ]
clear_external || exit 1
sh ./trial.sh
[ "$(wm user-rotation)" = free ]
rotation=$(settings get system user_rotation)
case "$rotation" in 0|1|2|3) echo "$rotation" >saved.rotation;; *) exit 1;; esac
[ "$(wm size)" = 'Physical size: 1880x3008' ]
[ "$(wm density)" = 'Physical density: 450' ]
identity
touchinfo | grep -q 'AssociatedDisplayUniqueIdByDescriptor: <none>'
dumpsys input | grep -A5 'NVTCapacitiveTouchScreen' | grep -q "Descriptor: $d"
grep -q ' dis mux:5 .*force:255 vote:255$' /proc/mmdvfs/mmdvfs_opp
rm -f keys.ready mapping.ready mapping.started
touch black.request
sh ./keys.sh 8>&- &
keys=$!
nohup sh ./session.sh guard $$ 8>&- </dev/null >/dev/null 2>&1 &
guard=$!
trap 'set +e; kill "$keys" 2>/dev/null; rm -f black.request; if [ -n "${linkpid:-}" ]; then kill "$linkpid" 2>/dev/null; fi; restore && kill "$guard" 2>/dev/null' EXIT
trap 'exit 1' HUP INT TERM
sleep 0.4
[ -f keys.ready ] && [ -f black.request ] || exit 1
cut -d. -f1 /proc/uptime >heartbeat
rm -f link.ready
./dpwatch "$$" 8>&- &
linkpid=$!
sleep 0.15
[ -f black.request ] && [ -e link.ready ] && kill -0 "$linkpid" || exit 1
external=$(external_id)
[ -n "$external" ]
[ "$(wm size -d "$external")" = "Physical size: 2560x1440" ]
[ "$(wm density -d "$external")" = "Physical density: 218" ]
saved_size=$(settings get global display_size_forced)
saved_density=$(settings get secure display_density_forced)
case "$saved_size" in ""|null) ;; *) exit 1;; esac
printf '%s\n' "$saved_size" >saved.size
printf '%s\n' "$saved_density" >saved.density
touch request dp_override
wm size 3008x1880 -d "$external"
wm density 450 -d "$external"
[ "$(settings get global display_size_forced)" = "$saved_size" ]
[ "$(settings get secure display_density_forced)" = "$saved_density" ]
touch voted
echo '5 3' >/sys/module/mtk_mmdvfs_debug/parameters/ap_set_rate
cmd device_state state 1
for attempt in 1 2 3 4 5 6 7 8 9 10; do
 isdp && break
 sleep 0.1
done
isdp
[ -f link.ready ]
touch changed
wm user-rotation lock 0
# Never set forced size or density on logical display 0.
[ "$(wm size)" = "Physical size: 2560x1440
Override size: 3008x1880" ]
[ "$(wm density)" = "Physical density: 218
Override density: 450" ]
# Let InputReader open a new descriptor with the full horizontal range.
[ ! -e "$aliasdev" ]
grep -qx NVTCapacitiveTouchScreen /sys/class/input/event4/device/name
chmod 755 axis
touch wide
./axis wide
touch linked_touch
ln /dev/input/event4 "$aliasdev"
sleep 0.5
d=43582a7160fa21f5995b270a5d9edefe111647f7
dumpsys input | grep -A2 "Path: $aliasdev" | grep -F "Descriptor: $d" >/dev/null
identity
touch route
service call input 56 s16 "$d" s16 "$ext"
sleep 1
isdp
cmd display get-displays | grep "^Display id 0:" | grep -q "real 3008 x 1880,"
dumpsys input | grep -q "FocusedDisplayId: 0$"
touchinfo | grep -F 'physicalFrame=[128, 0, 2432, 1440]' >/dev/null
touchinfo | grep -F "Viewport EXTERNAL: displayId=0, uniqueId=$ext," | grep -F 'logicalFrame=[0, 0, 3008, 1880], physicalFrame=[128, 0, 2432, 1440]' >/dev/null
cmd display get-active-mode 0 | grep -q '2560x1440, Refresh Rate: *165.00'
for attempt in 1 2 3 4 5 6 7 8 9 10; do
 cut -d. -f1 /proc/uptime >beat.panel && mv beat.panel heartbeat
 head -14 /proc/mtkfb | grep -q 'CRTC0 wk active:0;  CRTC1 wk active:1' && break
 [ -f black.request ] && [ -f link.ready ] || exit 1
 sleep 0.3
done
head -14 /proc/mtkfb | grep 'CRTC0 wk active:0;  CRTC1 wk active:1'
if [ "$1" != probe ]; then
 cut -d. -f1 /proc/uptime >beat.ui && mv beat.ui heartbeat
 sh ./refresh-ui.sh pulse || exit 1
 # Mapper must discover the expanded axis after DP has become logical 0.
 identity
 getevent -lp /dev/input/event4 | grep ABS_MT_POSITION_X | grep -q 'max 300799,'
 touch mapping.ready
 if [ "${2:-}" = start-shushu ]; then
  sh ./start-mapping.sh || exit 1
 fi
 touch session.active
 # HyperOS leaves the shade transparent on DP unless fallback backgrounds are requested.
 if [ "$(settings get secure background_blur_enable)" = 1 ]; then
  touch restore_blur
  settings put secure background_blur_enable 0
 fi
 sh ./home.sh 8>&- &
 homepid=$!
 echo ACTIVE
 read -r start rest </proc/uptime
 while true; do
  read -r now rest </proc/uptime
  [ "$1" = run ] || [ $(( ${now%%.*} - ${start%%.*} )) -lt 150 ] || break
  cut -d. -f1 /proc/uptime >beat.tmp && mv beat.tmp heartbeat
  [ -f link.ready ] && [ -f black.request ] && [ -f keys.ready ] && [ ! -f ../disable ] && [ ! -f ../remove ] &&
   grep -qx connected /sys/class/drm/card0-DP-1/status && isdp &&
   touchinfo | grep -F 'physicalFrame=[128, 0, 2432, 1440]' >/dev/null || break
  fb=$(head -14 /proc/mtkfb)
  read -r bl </sys/class/mi_display/disp-DSI-0/backlight || break
  echo "$now DP=0 backlight=$bl $(echo "$fb" | grep "CRTC0 wk")" >>sample.log
  [ "$bl" = 0 ] && echo "$fb" | grep -q 'CRTC0 wk active:0;  CRTC1 wk active:1' || break
  if ! kill -0 "$homepid" 2>/dev/null; then
   sh ./home.sh 8>&- &
   homepid=$!
  fi
  sleep 1
 done
fi
} 8>session.lock
} 7>/data/adb/modules/kpad_dp_suite/only/lock
