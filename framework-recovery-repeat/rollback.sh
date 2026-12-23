#!/system/bin/sh
cd "${0%/*}" || exit 1
touch disable
rm -f armed
echo 'Disabled. Disconnect DP before reboot. Original framework returns next boot.'
