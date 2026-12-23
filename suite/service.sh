#!/system/bin/sh
cd "${0%/*}" || exit 1
while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 2; done
rm -f framework/boot.pending
nohup sh ./primary/service.sh </dev/null >/dev/null 2>&1 &
[ -f sync/target ] || echo off >sync/target
nohup sh ./game.sh </dev/null >/dev/null 2>&1 &
nohup unshare -m sh ./sync/control.sh worker </dev/null >/dev/null 2>&1 &
nohup sh ./audio.sh </dev/null >/dev/null 2>&1 &
nohup sh ./layout.sh worker </dev/null >/dev/null 2>&1 &

nohup sh ./draw.sh worker </dev/null >draw.log 2>&1 &
