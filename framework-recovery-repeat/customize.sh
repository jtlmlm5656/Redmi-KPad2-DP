[ "$(getprop ro.product.device)" = yili ] || abort "Unsupported device"
[ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || abort "Unsupported build"
backup=/data/adb/kpad-framework-backup/services-original.jar
sha256sum "$backup" | grep -q '^45e597dd6991349ec5ff8ae6a30fd7121f8015045cb97e54f47c9cced5fec3bd ' || abort "Original backup mismatch"
sha256sum /system/framework/services.jar | grep -Eq '^(45e597dd6991349ec5ff8ae6a30fd7121f8015045cb97e54f47c9cced5fec3bd|969e96c84352c60f4b161eda887bf76f787d4cb781b438f1491279b2b11f10d4|31d41ccfb00ad1441e524ff26ac2944a650765e73ba6601d08c8d4991088abd3) ' || abort "Live framework mismatch"
cp "$backup" "$MODPATH/original-services.jar" || abort "Backup failed"
touch "$MODPATH/armed"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/rollback.sh" 0 0 0755
