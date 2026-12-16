#!/system/bin/sh
SKIPUNZIP=0
TARGET=/vendor/lib64/hw/hwcomposer.mtk_common.so
EXPECTED_STOCK=bf41d1af8b3ab8f292decc3ef53c92d2477dd7e25d8bd5bf54abf9945f2a2c65
EXPECTED_PATCHED=c6674ecc87480ad97eacbbb149469ebfec031396f129940baa8fe621a927e99b

ui_print "- OPlusAutoHR MTK Yili Test 0.4 (Redmi KPad2 / yili / MT6993)"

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
