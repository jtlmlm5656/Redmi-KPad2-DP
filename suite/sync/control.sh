#!/system/bin/sh
cd "${0%/*}" || exit 1
umask 077
dp=/sys/class/drm/card0-DP-1
ext() { cmd display get-displays | awk '/^Display id .*type EXTERNAL,/ {sub(/:/,"",$3); print $3;exit}'; }
rate() { [ -n "$1" ] && cmd display get-active-mode "$1" | awk '/Mode ID:/ {print int($8+0.5)}'; }
getpair() { e=$(ext); a=$(rate 0); b=$(rate "$e"); }
case "$1" in
 status) exec sh ../solo.sh status;;
 pair) getpair; echo "${a:--} ${b:--} $(cat target 2>/dev/null)"; cat message 2>/dev/null; exit 0;;
 60|120|165|off) exec 8>../only/lock || exit 1; flock -n 0 <&8 || exit 1; echo "正在切换" >message; echo "$1" >next.$$; mv next.$$ target; touch refresh; exit;;
 worker) ;;
 *) exit 1;;
esac
mount -o rprivate none / || exit 1
mount -t debugfs -o nosuid,nodev,noexec debugfs /sys/kernel/debug || true
ov=/sys/kernel/debug/dri/0/DP-1/edid_override
msg() { echo "$*" >message; }
clearov() {
 if [ -f owned ]; then
  if cmp -s "$ov" "$(cat owned).bin"; then printf reset >"$ov" || return 1; fi
  rm -f owned
 fi
}
restore() {
 if [ -s saved ]; then
  while read ns key old want; do
   [ "$(settings get "$ns" "$key")" = "$want" ] || continue
   if [ "$old" = null ]; then settings delete "$ns" "$key" >/dev/null; else settings put "$ns" "$key" "$old"; fi
  done <saved
  cmd display reset-user-preferred-display-mode 0
  rm -f saved
 fi
}
finish() { clearov; restore; rm -f worker.pid; }
trap 'exit' TERM INT
trap finish EXIT
echo $$ >worker.pid
clearov; restore
setinner() {
 : >saved.tmp
 for pair in system:peak_refresh_rate secure:user_refresh_rate secure:miui_refresh_rate system:min_refresh_rate; do
  ns=${pair%:*}; key=${pair#*:}; old=$(settings get "$ns" "$key") || return 1
  echo "$old" | grep -Eq '^(null|[0-9]+([.][0-9]+)?)$' || return 1
  echo "$ns $key $old $1" >>saved.tmp
 done
 mv saved.tmp saved
 while read ns key old want; do settings put "$ns" "$key" "$want" || return 1; done <saved
 cmd display set-user-preferred-display-mode 1880 3008 "$1" 0 false
}
linked() { grep -qx connected "$dp/status"; }
# Ignore the unit serial and its checksum after validating every block.
profile() {
 od -An -tu1 -v "$1" | awk '{
  for(i=1;i<=NF;i++){
   sum+=$i
   if((n<113 || n>125) && n!=127) printf "%03d",$i
   n++
   if(n%128==0 && sum%256!=0) exit 1
  }
 } END {if(n!=256 && n!=384) exit 1}'
}
known() {
 local current expected f
 current=$(profile "$dp/edid") || return 1
 for f in original.bin 60.bin 120.bin; do
  expected=$(profile "$f") || continue
  [ "$current" = "$expected" ] && return 0
 done
 return 1
}
fail() { clearov; restore; msg "$* · 已保留所选档位"; paused="$t"; rm -f refresh; }
prepare_mode() {
 case "$t" in
  60|120) ;;
  *) clearov; return 0;;
 esac
 [ -f "$ov" ] || return 1
 if [ -f owned ] && grep -qx "$t" owned && cmp -s "$ov" "$t.bin"; then return 0; fi
 clearov || return 1
 [ "$(wc -c <"$ov")" = 0 ] || return 1
 echo "$t" >owned || return 1
 cat "$t.bin" >"$ov" && cmp -s "$ov" "$t.bin"
}
while [ ! -f stop ] && [ ! -f ../disable ] && [ ! -f ../remove ]; do
 t=$(cat target)
 if ! linked; then
  paused=
  restore
  if prepare_mode; then
   case "$t" in
    60|120) note="等待 DP 连接 · 已预载 $t Hz";;
    *) note="等待 DP 连接";;
   esac
  else
   note="预载未成功，连接后再尝试"
  fi
  sleep 1
  grep -qx "$note" message 2>/dev/null || msg "$note"
  continue
 fi
 sleep 1
 if [ -f owned ]; then
  for i in $(seq 1 8); do
   linked && [ ! -f stop ] && [ "$(cat target)" = "$t" ] || break
   b=$(rate "$(ext)")
   [ "$b" = "$t" ] && break
   sleep 1
  done
  clearov
  linked && [ ! -f stop ] && [ "$(cat target)" = "$t" ] || continue
 fi
 if [ "$paused" = "$t" ] && [ ! -f refresh ]; then continue; fi
 paused=
 case "$t" in
 off) clearov; restore; rm -f refresh; if grep -Eq "正在切换|等待 DP 连接" message; then msg "已释放同频设置，拔插 DP 可恢复外屏默认档"; fi; continue;;
 60|120|165) ;;
 *) continue;;
 esac
 if ! linked; then restore; msg '等待 DP 连接'; continue; fi
 if ! known; then
  restore
  msg '等待显示器识别'
  sleep 2
  linked || continue
  if ! known; then msg '显示器未匹配，暂停同频'; sleep 3; continue; fi
 fi
 getpair
 if [ "$b" != "$t" ]; then
  sleep 1
  [ "$(cat target)" = "$t" ] || continue
  getpair
 fi
 if [ "$b" != "$t" ]; then
  restore; clearov
  if [ "$t" != 165 ]; then
   [ -f "$ov" ] && [ "$(wc -c <"$ov")" = 0 ] || { fail '接口已占用'; continue; }
   echo "$t" >owned
   cat "$t.bin" >"$ov" && cmp -s "$ov" "$t.bin" || { fail '无法设置外屏档位'; continue; }
  fi
  msg '请在 60 秒内拔插一次 DP 线'
  echo detect >"$dp/status"
  for i in $(seq 1 60); do
   sleep 1
   [ "$(cat target)" = "$t" ] && [ ! -f stop ] || break
   linked || continue
   b=$(rate "$(ext)")
   [ "$b" = "$t" ] && break
  done
  clearov
  [ "$(cat target)" = "$t" ] && [ ! -f stop ] || continue
  if ! linked; then restore; msg '等待 DP 连接'; continue; fi
  if [ "$b" != "$t" ] || ! known; then fail '外屏切换失败，请重新插拔恢复原生模式'; continue; fi
 fi
 [ "$(cat target)" = "$t" ] && [ ! -f stop ] || continue
 if [ ! -s saved ] || [ "$(head -1 saved | awk '{print $4}')" != "$t" ]; then
  restore
  for n in 1 2 3 4; do [ -f ../game120.active ] || break; sleep 1; done
  [ "$(cat target)" = "$t" ] || continue
  setinner "$t" || { fail '内屏设置失败'; continue; }
  rm -f refresh
  sleep 1
 fi
 for attempt in 1 2 3 4; do
  [ "$(cat target)" = "$t" ] && [ ! -f stop ] && linked || break
  getpair
  [ "$b" = "$t" ] || break
  if [ "$a" = "$t" ] && [ ! -f refresh ]; then
   grep -qx "已同步 $t Hz" message || msg "已同步 $t Hz"
   sleep 1
   break
  fi
  if [ "$attempt" = 4 ]; then
   fail "内屏未能保持 $t Hz，已撤销请求。请检查省电或应用限帧设置"
   break
  fi
  msg "外屏已达 $t Hz，正在重新请求内屏同频"
  rm -f refresh
  cmd display reset-user-preferred-display-mode 0
  while read ns key old want; do
   [ "$(settings get "$ns" "$key")" = "$want" ] || settings put "$ns" "$key" "$want"
  done <saved
  cmd display set-user-preferred-display-mode 1880 3008 "$t" 0 false
  sleep 2
 done
done
