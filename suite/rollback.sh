#!/system/bin/sh
cd "${0%/*}" || exit 1
rm -f primary/black.request
touch disable
echo 'Restore the internal screen, disconnect DP, then reboot. Original framework returns.'
