#!/system/bin/sh
old=/data/adb/modules/kpad_dp_suite
for f in sync/target draw.off layout.on layout.saved; do
 [ ! -f "$old/$f" ] || cp "$old/$f" "$MODPATH/$f" || abort "Cannot migrate $f"
done
set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in service.sh post-fs-data.sh uninstall.sh kpad_draw only/panel only/dpwatch; do
 set_perm "$MODPATH/$f" 0 0 0755
done
