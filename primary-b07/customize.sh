[ "$(getprop ro.product.device)" = yili ] && [ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || abort "Unsupported build"
touch "$MODPATH/armed" || abort "Cannot arm"
ui_print "- One boot only. Disconnect DP before reboot."

set_perm "$MODPATH/dpwatch" 0 0 0755
set_perm "$MODPATH/axis" 0 0 0755
