[ "$(getprop ro.product.device)" = yili ] && [ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || abort "Unsupported build"
[ ! -e /data/adb/modules/kpad_primary_lab/request ] && [ ! -e /data/adb/modules/kpad_dp_suite/primary/request ] || abort "Restore internal display first"
backup=/data/adb/kpad-framework-backup/services-original.jar
if sha256sum /system/framework/services.jar | grep -q ^45e597dd6991349ec5ff8ae6a30fd7121f8015045cb97e54f47c9cced5fec3bd; then
 cp /system/framework/services.jar "$MODPATH/framework/original-services.jar" || abort "Backup failed"
else
 sha256sum "$backup" | grep -q ^45e597dd6991349ec5ff8ae6a30fd7121f8015045cb97e54f47c9cced5fec3bd || abort "Original framework missing"
 cp "$backup" "$MODPATH/framework/original-services.jar" || abort "Backup failed"
fi
mkdir -p "$MODPATH/only"
#!/system/bin/sh
old=/data/adb/modules/kpad_dp_suite
for f in sync/target draw.off layout.on layout.saved shushuys.path; do
 [ ! -f "$old/$f" ] || cp "$old/$f" "$MODPATH/$f" || abort "Cannot migrate $f"
done
set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in service.sh post-fs-data.sh uninstall.sh kpad_draw primary/axis primary/dpwatch; do
 set_perm "$MODPATH/$f" 0 0 0755
done

set_perm "$MODPATH/framework-boot.sh" 0 0 0755

[ ! -f "$MODPATH/shushuys.path" ] || set_perm "$MODPATH/shushuys.path" 0 0 0600
set_perm "$MODPATH/mapper.mode" 0 0 0600
