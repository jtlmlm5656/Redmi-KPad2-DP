#!/system/bin/sh
cd "${0%/*}" || exit 1
[ -f armed ] || exit 0
mv armed consumed || exit 1
sync
exec >boot.log 2>&1
sh ./mount-lab.sh
