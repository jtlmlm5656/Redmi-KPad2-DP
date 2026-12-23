#!/system/bin/sh
set -eu
[ "$(getprop ro.product.device)" = yili ]
[ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ]
[ "${1:-}" = check ] || [ "$(getprop sys.boot_completed)" != 1 ]
vendor=/vendor/etc/displayconfig
state=/data/system/devicestate
layout=display_layout_configuration.xml
config=device_state_configuration.xml
[ ! -e "/data/system/displayconfig/$layout" ]
[ ! -e "/odm/etc/displayconfig/$layout" ]
[ ! -e "$vendor/$layout" ]
[ ! -L "$state" ]
if [ -d "$state" ]; then [ -z "$(ls -A "$state")" ]; else
 mkdir -m 755 "$state"
 chown system:system "$state"
 restorecon "$state"
fi
src=$(mktemp -d /dev/kpad_lab.XXXXXX)
mkdir "$src/state" "$src/layout"
cp "$config" "$src/state/"
cp "$vendor"/*.xml "$src/layout/"
cp "$layout" "$src/layout/"
chmod 755 "$src/state" "$src/layout"
chmod 644 "$src/state"/* "$src/layout"/*
chown -R system:system "$src/state"
chcon -R u:object_r:system_data_file:s0 "$src/state"
chcon -R u:object_r:vendor_configs_file:s0 "$src/layout"
mount --bind "$src/layout" "$vendor"
trap 'umount "$vendor"' EXIT
cmp "$layout" "$vendor/$layout"
mount --bind "$src/state" "$state"
trap 'umount "$state"; umount "$vendor"' EXIT
cmp "$config" "$state/$config"
echo 'CONFIGS VERIFIED'
[ "${1:-}" = check ] && exit 0
trap - EXIT
