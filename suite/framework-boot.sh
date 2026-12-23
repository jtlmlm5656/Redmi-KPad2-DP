#!/system/bin/sh
cd "${0%/*}" || exit 1
exec >framework/boot.log 2>&1
[ ! -e disable ] && [ ! -e remove ] || exit 0
if [ -f framework/boot.pending ]; then
 touch disable
 echo "Previous boot incomplete. Module disabled for rollback."
 exit 1
fi
grep -qx connected /sys/class/drm/card0-DP-1/status && { echo "Disconnect DP before boot"; exit 1; }
touch framework/boot.pending
sync
[ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || exit 1
sha256sum /system/framework/services.jar | grep -q '^45e597dd6991349ec5ff8ae6a30fd7121f8015045cb97e54f47c9cced5fec3bd ' || exit 1
sha256sum framework/services.jar | grep -q '^31d41ccfb00ad1441e524ff26ac2944a650765e73ba6601d08c8d4991088abd3 ' || exit 1
mkdir -p /dev/kpad_framework
cp framework/services.jar /dev/kpad_framework/services.jar || exit 1
chmod 644 /dev/kpad_framework/services.jar
chcon u:object_r:system_file:s0 /dev/kpad_framework/services.jar || exit 1
mount --bind /dev/kpad_framework/services.jar /system/framework/services.jar

[ "$?" = 0 ] || exit 1
(cd primary && sh ./mount-lab.sh) || exit 1
touch framework/ready
