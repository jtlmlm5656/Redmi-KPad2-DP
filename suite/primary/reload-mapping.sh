#!/system/bin/sh
cd "${0%/*}" || exit 1
f=/data/adb/leimu/root-shushuys-2.3.6.sh
[ -x "$f" ] && [ ! -L "$f" ] || exit 0
sha256sum "$f" | grep -q '^e33e1436164f31a9a5d0167bea6c9b79b3c092458606284a9e0d8fb39d992270 ' || exit 1
if p=$(sh ./mapper-state.sh); then
 kill -TERM "$p" || exit 1
 for n in $(seq 1 20); do
  sh ./mapper-state.sh >/dev/null
  rc=$?
  [ "$rc" = 1 ] && break
  [ "$rc" = 0 ] || exit 1
  sleep 0.1
 done
 if [ "$rc" = 0 ]; then
  current=$(sh ./mapper-state.sh) || exit 1
  [ "$current" = "$p" ] || exit 1
  kill -KILL "$p" || exit 1
  for n in $(seq 1 20); do
   sh ./mapper-state.sh >/dev/null
   rc=$?
   [ "$rc" = 1 ] && break
   [ "$rc" = 0 ] || exit 1
   sleep 0.1
  done
 fi
 [ "$rc" = 1 ] || exit 1
else
 [ "$?" = 1 ] || exit 1
fi
if [ "${1:-}" = stop ]; then exit 0; fi
(cd /data/adb/leimu && exec nohup "$f") 7>&- 8>&- 9>&- </dev/null >/dev/null 2>&1 &
