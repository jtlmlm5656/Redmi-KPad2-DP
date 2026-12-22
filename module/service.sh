#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
umask 077
[ "$(getprop ro.product.device)" = yili ] || exit 1
dp=/sys/class/drm/card0-DP-1
linked(){
 [ ! -e only/black.request ] && [ ! -e only/powered ] && [ ! -e only/voted ] &&
 [ ! -e /data/adb/modules/kpad_dp_suite/layout.on ] &&
 [ ! -e disable ] && [ ! -e remove ] && [ ! -e global.pause ] &&
 read -r v < "$dp/status" && [ "$v" = connected ] &&
 read -r v < "$dp/enabled" && [ "$v" = enabled ]
}
external(){
 cmd display get-displays | awk '/type EXTERNAL/ && /state ON/ && /real 2560 x 1440/ {ok=1} END{exit !ok}'
}
panel=/sys/class/mi_display/disp-DSI-0
unblank(){
 [ -f blanked ] || return 0
 read -r saved <blanked || return 1
 case "$saved" in ''|*[!0-9]*) return 1;; esac
 [ "$saved" -gt 0 ] && [ "$saved" -le 4095 ] || return 1
 echo $((saved / 2 + 1)) > "$panel/backlight"
 sleep 0.25
 echo "$saved" > "$panel/backlight" && rm -f blanked
}
blank(){
 [ -f blanked ] && return 0
 read -r saved <"$panel/brightness_clone" || return 1
 case "$saved" in ''|*[!0-9]*) return 1;; esac
 [ "$saved" -gt 0 ] && [ "$saved" -le 4095 ] || return 1
 echo "$saved" >blanked.tmp && mv blanked.tmp blanked && echo 0 >"$panel/backlight"
}
show(){
 unblank || return 1
 [ -e dark ] || return 0
 read -r level mode <dark || return 1
 case "$level" in ''|*[!0-9]*) return 1;; esac
 settings put system screen_brightness "$level" && settings put system screen_brightness_mode "$mode" && rm -f dark
}
restore(){
 show || return 1
 [ -f original ] || return 0
 read -r size rot auto density < original || return 1
 case "$density" in reset) ;; ""|*[!0-9]*) return 1;; esac
 case "$size" in reset|[0-9]*x[0-9]*) ;; *) return 1;; esac
 case "$rot:$auto" in [0123]:[01]) ;; *) return 1;; esac
 wm size "$size" >/dev/null || return 1
 wm density "$density" >/dev/null || return 1
 wm user-rotation lock "$rot" >/dev/null || return 1
 if [ "$auto" = 1 ]; then wm user-rotation free >/dev/null || return 1; fi
 rm -f original
}
begin(){
 sleep 2
 linked && external || return 1
 size=$(wm size | sed -n 's/^Override size: //p')
 size=${size:-reset}
 density=$(wm density | sed -n 's/^Override density: //p')
 density=${density:-reset}
 rot=$(settings get system user_rotation)
 auto=$(settings get system accelerometer_rotation)
 case "$rot:$auto" in [0123]:[01]) ;; *) return 1;; esac
 angle=$(dumpsys input 2>/dev/null | sed -n 's/.*Viewport INTERNAL: displayId=0, .*orientation=\([13]\),.*/\1/p' | head -1)
 angle=${angle:-3}
 echo "$size $rot $auto $density" >original.tmp && mv original.tmp original || return 1
 wm user-rotation lock "$angle" >/dev/null && wm density 300 >/dev/null && wm size 1440x2560 >/dev/null || return 1
 sleep 1
 linked && external && cmd display get-displays | grep '^Display id 0:' | grep -q 'real 2560 x 1440'
}
dim(){
 [ -e dark ] && return 0
 level=$(settings get system screen_brightness)
 mode=$(settings get system screen_brightness_mode)
 case "$level" in ''|*[!0-9]*) return 1;; esac
 case "$mode" in 0|1) ;; *) return 1;; esac
 [ "$level" -gt 40 ] || return 1
 echo "$level $mode" > dark.tmp && mv dark.tmp dark || return 1
 settings put system screen_brightness_mode 0 && settings put system screen_brightness 40
}
while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 4; done

watch=
stopkeys(){
 rm -f keys.ready dim.request black.request
 if [ -n "$watch" ]; then kill "$watch" 2>/dev/null; wait "$watch" 2>/dev/null; watch=; fi
}
cleanup(){ stopkeys; restore; }
trap cleanup EXIT
trap 'exit' HUP TERM INT
rm -f keys.ready dim.request black.request
restore || exit 1
# Display power and clock votes reset on reboot. Never resume a panel-off session.
rm -f only/black.request only/link.ready only/keys.ready only/powered only/voted
[ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || exit 0
while [ ! -e disable ] && [ ! -e remove ]; do
 if linked; then
  if [ ! -e original ]; then
   if ! begin; then restore; sleep 1; continue; fi
   sh ./keys.sh &
   watch=$!
  fi
  if [ -n "$watch" ] && ! kill -0 "$watch" 2>/dev/null; then stopkeys; fi
  if [ -f black.request ] && [ ! -e dark ] && [ -f keys.ready ] && linked && external; then
   blank || { rm -f black.request; unblank; }
  elif [ -e blanked ] || [ -e black.request ]; then
   rm -f black.request dim.request
   unblank
  elif [ -f dim.request ] && [ -f keys.ready ] && linked && { [ -f dark ] || external; }; then
   dim || { rm -f dim.request; show; }
  else
   rm -f dim.request
   if [ -e dark ]; then show; fi
  fi
 elif [ -e blanked ] || [ -e original ] || [ -e dark ] || [ -n "$watch" ]; then
  stopkeys
  restore
 fi
 sleep 1
done
