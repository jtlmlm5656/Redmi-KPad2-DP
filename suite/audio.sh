#!/system/bin/sh
cd "${0%/*}" || exit 1
while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 3; done
while [ ! -e disable ] && [ ! -e remove ]; do
 if grep -qx connected /sys/class/drm/card0-DP-1/status; then
  if dumpsys audio | awk '/^- STREAM_MUSIC:/{m=1} m && /Devices:/ {if ($2=="hdmi(400)" && NF==2) ok=1;m=0} END{exit !ok}'; then
   CLASSPATH="$PWD/classes.dex" app_process /system/bin Route speaker >last.log 2>&1
  fi
  sleep 8
 else
  sleep 2
 fi
done
