#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
umask 077
case "$1" in
 on) rm -f draw.off; exit $?;;
 off) touch draw.off; exit $?;;
 status)
  if [ -f draw.off ]; then echo "off 已关闭 · 沿用系统镜像"
  elif ! flock -n 0 <draw.lock; then echo "on $(cat draw.msg 2>/dev/null || echo 正在启动)"
  else echo "on 服务未启动，请检查模块"; fi
  exit;;
 worker) ;;
 *) exit 1;;
esac
exec 9>draw.lock
flock -n 0 <&9 || exit 0
msg(){ [ "$lastmsg" = "$*" ] || echo "$*" >draw.msg; lastmsg="$*"; }
# Request one fresh composition after attaching or detaching the mirror.
refresh(){
 [ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || return 0
 service call SurfaceFlinger 1005 >/dev/null 2>&1
}
stop_draw(){
 if [ -n "$child" ]; then kill "$child" 2>/dev/null; wait "$child" 2>/dev/null; refresh; fi
 child=; prev=
}
trap stop_draw EXIT
trap 'exit' TERM INT
geometry(){
 cmd display get-displays 2>/dev/null | awk '
 /^Display id / {
   id=$3; sub(/:$/,"",id)
   for(i=1;i<=NF;i++) if($i=="real"){w=$(i+1);h=$(i+3);sub(/,$/,"",h);break}
   if(id=="0" && /local:4627039422300187648/){a=w;b=h}
   if(/type EXTERNAL,/ && /uniqueId "local:/ && /state ON,/ && /rotation 0,/){d=id;x=w;y=h;n++}
 }
 END{if(n==1 && d>0 && a && b && x && y)print d,a,b,x,y}'
}
while [ ! -f disable ] && [ ! -f remove ] && [ ! -f draw.stop ]; do
 if [ -f draw.off ]; then stop_draw; msg 已暂停; sleep 1; continue; fi
 if ! grep -qx connected /sys/class/drm/card0-DP-1/status; then
  stop_draw; msg 等待外屏连接; sleep 1; continue
 fi
 g=$(geometry)
 if [ -z "$g" ]; then stop_draw; msg 等待可用的横向外屏
 elif [ "$prev" != "$g" ] || ! kill -0 "$child" 2>/dev/null; then
  stop_draw
  set -- $g
  stack=$(dumpsys display 2>/dev/null | awk -F= -v id="$1" '/^    mDisplayId=/{hit=($2==id)} hit && /^    mLayerStack=/{s=$2} hit && /^    mHasContent=/{if($2=="false")print s;hit=0}')
  case "$stack" in ''|0|*[!0-9]*) msg 等待系统镜像; sleep 2; continue;; esac
  [ -f draw.off ] && continue
  ./kpad_draw "$stack" "$2" "$3" "$4" "$5" 9>&- &
  child=$!
  sleep 0.3
  if kill -0 "$child" 2>/dev/null; then refresh; prev=$g; msg 已开启 · 外屏同步绘制
  else stop_draw; msg 镜像启动失败，稍后重试; sleep 8; fi
 fi
 sleep 1
done
