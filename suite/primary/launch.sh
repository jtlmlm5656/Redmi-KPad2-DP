#!/system/bin/sh
cd "${0%/*}" || exit 1
[ ! -f request ] && [ ! -f black.request ] || exit 1
# Get the session lock before a concurrent launch can stop a working mapper.
{
 flock -n 0 <&9 || exit 1
 sh ./trial.sh || exit 1
 mode=manual
 if [ -x /data/adb/leimu/root-shushuys-2.3.6.sh ]; then
  sh ./reload-mapping.sh stop || exit 1
  mode=start-shushu
 fi
 exec sh ./session.sh run "$mode" 9>&-
} 9>launch.lock
