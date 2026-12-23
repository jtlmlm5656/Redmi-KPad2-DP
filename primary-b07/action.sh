#!/system/bin/sh
case "$0" in */*) cd "${0%/*}" || exit 1;; esac
if [ -f request ]; then
 rm -f black.request
 echo '已请求恢复内屏'
 exit
fi
sh ./trial.sh || { echo '请确认本次启动已加载测试布局、横屏解锁、接入指定 DP，并关闭全屏及仅第二屏幕'; exit 1; }
case "${1:-}" in
 start-shushu)
  if sh ./mapper-state.sh >/dev/null; then echo '请先退出当前映射，再切换主屏。'; exit 1
  else [ "$?" = 1 ] || { echo '映射进程身份未确认，已停止。'; exit 1; }; fi
  mode=start-shushu;;
 *) mode=manual;;
esac
nohup sh ./session.sh test "$mode" </dev/null >/dev/null 2>&1 &
echo '正在切换 DP 主屏。约 150 秒后恢复，按一次实体音量键提前退出。'
for i in $(seq 1 25); do
 if [ -f session.active ] && [ -f black.request ]; then
  if [ "$mode" = start-shushu ]; then echo "主屏已接管，已确认映射进程运行。"; else echo '主屏已接管。现在可启动键鼠映射，已运行的映射需退出再启动。'; fi
  exit 0
 fi
 sleep 1
done
echo '未确认主屏接管，请检查状态。'
exit 1
