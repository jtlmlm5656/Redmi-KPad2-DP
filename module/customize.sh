#!/system/bin/sh
SKIPUNZIP=0
TARGET=/vendor/lib64/hw/hwcomposer.mtk_common.so
EXPECTED_STOCK=bf41d1af8b3ab8f292decc3ef53c92d2477dd7e25d8bd5bf54abf9945f2a2c65
EXPECTED_PATCHED=c6674ecc87480ad97eacbbb149469ebfec031396f129940baa8fe621a927e99b

ui_print "- Redmi KPad2 DP 2.6.0"
[ "$(getprop ro.product.device)" = yili ] && [ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || abort "! Unsupported device or OS"
touch "$MODPATH/global.pause" || abort "! Cannot initialize layout"
chmod 755 "$MODPATH/only/panel" "$MODPATH/only/dpwatch" || abort "! Missing panel helpers"
if [ -f /data/adb/modules/kpad_dp_suite/post-fs-data.sh ]; then
 ui_print "- Sharing HWC with KPad2 suite"
fi

PLATFORM=$(getprop ro.board.platform)
if [ "$PLATFORM" != "mt6993" ]; then
  ui_print "! ro.board.platform = $PLATFORM (expected mt6993)"
  abort "! Wrong platform; refusing to install"
fi

if [ ! -f "$TARGET" ]; then
  abort "! $TARGET not found"
fi

ACTUAL=$(sha256sum "$TARGET" 2>/dev/null | awk '{print $1}')
case "$ACTUAL" in
  "$EXPECTED_STOCK"|"$EXPECTED_PATCHED") ;;
  *)
    ui_print "! Stock:   $EXPECTED_STOCK"
    ui_print "! Patched: $EXPECTED_PATCHED"
    ui_print "! Actual:  $ACTUAL"
    abort "! Unsupported hwcomposer.mtk_common.so build; refusing to install"
    ;;
esac

ui_print "- Known yili binary matched ($ACTUAL)"
ui_print "- Patch: getMode preferred veto tbnz @0x19a198 -> NOP"
ui_print "- Reboot required; test with DP disconnected during boot"
