#!/system/bin/sh
# Listen only on the physical PMIC buttons, never the keyboard or touchscreen.
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
if [ "$1" = only ]; then cd only || exit 1; fi
for name in /sys/class/input/event*/device/name; do
 [ "$(cat "$name")" = mtk-pmic-keys ] || continue
 dev=${name%/device/name}
 dev=/dev/input/${dev##*/}
 break
done
[ -c "$dev" ] || exit 1
umask 077
pipe=keys.pipe.$$
mkfifo "$pipe" || exit 1
trap 'rm -f keys.ready "$pipe"; if [ -n "$reader" ]; then kill "$reader" 2>/dev/null; fi' EXIT
trap 'exit' HUP TERM INT
getevent -l "$dev" > "$pipe" &
reader=$!
exec 3<"$pipe"
sleep 0.2
kill -0 "$reader" 2>/dev/null || exit 1
touch keys.ready
last=-5
count=0
while read -r type code value extra <&3; do
 [ "$type" = EV_KEY ] && [ "$value" = DOWN ] || continue
 case "$code" in KEY_VOLUMEUP|KEY_VOLUMEDOWN) ;; *) continue;; esac
 [ "$1" = only ] || rm -f dim.request black.request
 read -r now rest </proc/uptime
 now=${now%%.*}
 if [ $((now-last)) -gt 2 ]; then count=0; last=$now; fi
 count=$((count+1))
 if [ "$count" -ge 3 ]; then
  if [ "$1" = only ]; then rm -f black.request; exit 0; fi
  touch global.pause
  input keyevent WAKEUP
  exit 0
 fi
done
