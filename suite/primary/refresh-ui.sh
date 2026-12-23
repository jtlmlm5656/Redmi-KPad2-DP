#!/system/bin/sh
cd "${0%/*}" || exit 1
umask 077
exec 9>ui-refresh.lock
flock -n 0 <&9 || exit 1
restore(){
 [ -f font.saved ] || return 0
 read -r value <font.saved || return 1
 case "$value" in
 null) settings delete system font_scale >/dev/null || return 1;;
 ""|*[!0-9.]*) return 1;;
 *) settings put system font_scale "$value" || return 1;;
 esac
 rm -f font.saved
}
restore || exit 1
[ "${1:-}" = restore ] && exit 0
old=$(settings get system font_scale)
case "$old" in null) base=1;; ""|*[!0-9.]*) exit 1;; *) base=$old;; esac
# A small reversible configuration change invalidates SystemUI's stale width.
next=$(awk -v x="$base" 'BEGIN{if(x<0.5||x>3)exit 1;printf "%.4f",x+0.001}') || exit 1
printf '%s\n' "$old" >font.saved || exit 1
trap restore EXIT
trap 'exit 1' HUP INT TERM
settings put system font_scale "$next" || exit 1
sleep 0.3
restore || exit 1
trap - EXIT
