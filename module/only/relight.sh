#!/system/bin/sh
p=/sys/class/mi_display/disp-DSI-0
dumpsys power | grep -q 'mWakefulness=Awake' || exit 1
read -r level <"$p/brightness_clone" || exit 1
case "$level" in ''|*[!0-9]*) exit 1;; esac
[ "$level" -gt 0 ] && [ "$level" -le 4095 ] || exit 1
echo $((level/2+1)) >"$p/backlight" || exit 1
sleep 0.3
echo "$level" >"$p/backlight"