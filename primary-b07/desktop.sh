#!/system/bin/sh
cd "${0%/*}" || exit 1
[ -f request ] && [ -f black.request ] && [ ! -e disable ] || exit 0
dumpsys display | grep -A1 '^    mDisplayId=0$' | grep -F '(local:4639175559211316225)' >/dev/null || exit 0
dumpsys window policy | grep 'showing=false' >/dev/null || exit 0
dumpsys activity activities | grep 'topResumedActivity=.*com.miui.home/.launcher.Launcher ' >/dev/null && exit 0
am start --display 0 -a android.intent.action.MAIN -c android.intent.category.HOME -n com.miui.home/.launcher.Launcher
