#!/system/bin/sh
cd "${0%/*}" || exit 1
sh ./refresh-ui.sh restore
if [ -f request ]; then sh ./session.sh reset; fi
if [ -f dp_override ]; then exec sh ./session.sh reconnect; fi
