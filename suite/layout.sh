#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
umask 077
dp=/sys/class/drm/card0-DP-1/status
connected(){ grep -qx connected "$dp"; }
status(){ echo "$*" >layout.msg; }
restore(){
 [ -f layout.saved ] || return 0
 read -r size rot auto <layout.saved || return 1
 echo "$size" | grep -Eq '^(reset|[0-9]+x[0-9]+)$' || return 1
 case "$rot:$auto" in [0123]:[01]) ;; *) return 1;; esac
 wm size "$size" >/dev/null || return 1
 wm user-rotation lock "$rot" >/dev/null || return 1
 if [ "$auto" = 1 ]; then wm user-rotation free >/dev/null || return 1; fi
 rm -f layout.saved
 status '已恢复原布局'
}
case "$1" in
 on) exec 8>only/lock || exit 1; flock -n 0 <&8 || exit 1; touch layout.on; exit;;
 cancel) rm -f layout.on; exit;;
 status) if [ ! -f layout.on ]; then echo 已取消全屏; elif ! connected; then echo 已记住全屏，等待DP连接; elif [ -f layout.msg ]; then cat layout.msg; else echo 等待连接; fi; exit;;
 restore) restore; exit;;
 worker) ;;
 *) exit 1;;
esac
mode(){
 id=$(cmd display get-displays | awk '/^Display id .*type EXTERNAL,/ {sub(/:/,"",$3);print $3;exit}')
 [ -n "$id" ] || return 1
 cmd display get-active-mode "$id" | awk '/Mode ID:/ {sub(/,/,"",$5);print $5}'
}
apply(){
 w=${1%x*}; h=${1#*x}
 echo "$1" | grep -Eq '^[0-9]{3,5}x[0-9]{3,5}$' || return 1
 [ "$w" -gt "$h" ] && [ "$h" -ge 720 ] && [ "$w" -le 7680 ] || return 1
 target=$(awk -v w="$w" -v h="$h" 'BEGIN{s=3008/w;if(h*s>1880)s=1880/h;printf "%dx%d",int(h*s/2+.5)*2,int(w*s/2+.5)*2}')
 if [ ! -f layout.saved ]; then
  info=$(wm size) || return 1
  echo "$info" | grep -q 'Physical size: 1880x3008' || return 1
  size=$(echo "$info" | sed -n 's/^Override size: //p')
  rot=$(settings get system user_rotation)
  auto=$(settings get system accelerometer_rotation)
  case "$rot:$auto" in [0123]:[01]) ;; *) return 1;; esac
  echo "${size:-reset} $rot $auto" >layout.tmp && mv layout.tmp layout.saved || return 1
 fi
 angle=$(dumpsys display | awk -F= '/mCurrentOrientation=/{print $2;exit}')
 [ "$angle" = 1 ] || angle=3
 wm user-rotation lock "$angle" >/dev/null && wm size "$target" >/dev/null || return 1
 wm size | grep -q "$target" || return 1
 status "全屏中 · 外屏 $1"
}
echo $$ >layout.pid
trap 'exit' TERM INT
trap 'restore; rm -f layout.pid' EXIT
restore || exit 1
last=
rm -f layout.off
while [ ! -f disable ] && [ ! -f remove ] && [ ! -f layout.stop ]; do
 if [ ! -f layout.on ] || ! connected; then
  restore || { status '恢复失败，请重试'; sleep 1; continue; }
  last=
  if [ -f layout.on ] && ! connected; then grep -q 已记住 layout.msg 2>/dev/null || status "已记住全屏，等待 DP 连接"; fi
  sleep 1
  continue
 fi
 now=$(mode)
 if [ -n "$now" ] && [ "$last" != "$now" ]; then
  sleep 1
  if connected && [ -f layout.on ] && [ "$(mode)" = "$now" ]; then
   if apply "$now"; then last=$now; else restore; status '不支持此模式或应用失败'; last=$now; fi
  fi
 fi
 sleep 1
done
