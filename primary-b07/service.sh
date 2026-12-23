#!/system/bin/sh
# Interrupted trial: the next boot has no temporary layout.
cd "${0%/*}" || exit 1
[ -f request ] || [ -f dp_override ] || exit 0
while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 2; done
if [ ! -f request ]; then exec sh ./session.sh reconnect; fi
sh ./session.sh reset </dev/null >/dev/null 2>&1
