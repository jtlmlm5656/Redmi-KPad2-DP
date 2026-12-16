#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
umask 077
case "$1" in
 toggle) if [ -f global.pause ]; then set -- on; else set -- off; fi;;
esac
case "$1" in
 off) touch global.pause; rm -f dim.request black.request;;
 on) rm -f global.pause;;
 light) rm -f dim.request black.request;;
 dim|black) [ ! -e blanked ] && [ ! -e dark ] && [ -e original ] && [ ! -e global.pause ] && [ -e keys.ready ] && grep -qx connected /sys/class/drm/card0-DP-1/status || exit 1
      touch "$1.request";;
 status) ;;
 *) exit 2;;
esac
enabled=1; active=0; dark=0; key=0; plug=0
[ -f global.pause ] && enabled=0
[ -e original ] && active=1
[ -e dark ] && dark=1
[ -e keys.ready ] && key=1
grep -qx connected /sys/class/drm/card0-DP-1/status && plug=1
blank=0; [ -f blanked ] && blank=1
echo "$enabled $active $dark $key $plug $blank"
