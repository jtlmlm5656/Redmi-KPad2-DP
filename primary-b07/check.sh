#!/system/bin/sh
set -e
# Invoke with unshare -m, never in the boot namespace.
[ "$(readlink /proc/self/ns/mnt)" != "$(readlink /proc/1/ns/mnt)" ]
mount -o rprivate none /
sh ./mount-lab.sh check
[ ! -f /data/system/devicestate/device_state_configuration.xml ]
[ ! -f /vendor/etc/displayconfig/display_layout_configuration.xml ]
echo ROLLBACK_OK
