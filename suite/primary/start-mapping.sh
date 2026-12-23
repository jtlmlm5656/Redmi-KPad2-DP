#!/system/bin/sh
set -e
cd "${0%/*}"
[ -f mapping.ready ] && [ -f request ] && [ -f route ] && [ -f wide ] &&
 [ -f black.request ] && [ -f link.ready ] && [ ! -f mapping.started ] || exit 1
[ "$(cmd device_state print-state)" = 1 ]
dumpsys display | grep -A1 '^    mDisplayId=0$' | grep -Fq '(local:4639175559211316225)'
cmd display get-displays | grep '^Display id 0:' | grep -q 'real 3008 x 1880,'
getevent -lp /dev/input/event4 | grep ABS_MT_POSITION_X | grep -q 'max 300799,'
f=/data/adb/leimu/root-shushuys-2.3.6.sh
[ -x "$f" ] && [ ! -L "$f" ] || exit 1
sha256sum "$f" | grep -q '^e33e1436164f31a9a5d0167bea6c9b79b3c092458606284a9e0d8fb39d992270 '
[ -f black.request ] && [ -f link.ready ] || exit 1
(set -C; : >mapping.started) || exit 1
if sh ./mapper-state.sh >/dev/null; then exit 1; else [ "$?" = 1 ] || exit 1; fi
(cd /data/adb/leimu && exec nohup "$f") 7>&- 8>&- </dev/null >/dev/null 2>&1 &
for i in $(seq 1 48); do
 [ -f black.request ] && [ -f link.ready ] || exit 1
 cut -d. -f1 /proc/uptime >beat.mapping && mv beat.mapping heartbeat
 if sh ./mapper-state.sh >/dev/null; then exit 0; fi
 sleep 0.25
done
exit 1
