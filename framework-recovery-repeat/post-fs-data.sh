#!/system/bin/sh
cd "${0%/*}" || exit 1
[ -f armed ] && [ ! -e disable ] && [ ! -e remove ] || exit 0
mv armed consumed || exit 1
sync
[ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || exit 1
sha256sum /system/framework/services.jar | grep -q '^45e597dd6991349ec5ff8ae6a30fd7121f8015045cb97e54f47c9cced5fec3bd ' || exit 1
sha256sum services.jar | grep -q '^31d41ccfb00ad1441e524ff26ac2944a650765e73ba6601d08c8d4991088abd3 ' || exit 1
mkdir -p /dev/kpad_framework
cp services.jar /dev/kpad_framework/services.jar || exit 1
chmod 644 /dev/kpad_framework/services.jar
chcon u:object_r:system_file:s0 /dev/kpad_framework/services.jar || exit 1
mount --bind /dev/kpad_framework/services.jar /system/framework/services.jar
