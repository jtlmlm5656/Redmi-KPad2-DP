#!/system/bin/sh
cd "${0%/*}" || exit 1
. ./mapper-config.sh
mapper_reload_enabled || exit 0
mapper_load || exit 1
f=$mapper_executable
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
(cd "$mapper_directory" && exec nohup "$f") 7>&- 8>&- 9>&- </dev/null >/dev/null 2>&1 &
