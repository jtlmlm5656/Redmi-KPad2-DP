#!/system/bin/sh
cd "${0%/*}" || exit 1
sh ./framework-boot.sh || exit 1
exec >driver.log 2>&1
[ "$(getprop ro.product.device)" = yili ] || exit 1
[ "$(getprop ro.build.version.incremental)" = OS4.0.4.0.XAKCNXM ] || exit 1
[ "$(getprop ro.boot.slot_suffix)" = _a ] || exit 1
dst=/vendor/lib64/hw/hwcomposer.mtk_common.so
sha256sum /dev/block/by-name/vendor_boot_a | grep -q ^2188e917f83623a84600dfc9166d6445b94355a964944945aa19bf2182fbec57 || exit 1
sha256sum "$dst" | grep -q ^bf41d1af8b3ab8f292decc3ef53c92d2477dd7e25d8bd5bf54abf9945f2a2c65 || exit 1
mkdir -p /dev/kpad_hfr || exit 1
src=/dev/kpad_hfr/hwcomposer.mtk_common.so
cp hwcomposer.mtk_common.so "$src" && chmod 644 "$src" && chcon u:object_r:vendor_file:s0 "$src" || exit 1
sha256sum "$src" | grep -q ^c6674ecc87480ad97eacbbb149469ebfec031396f129940baa8fe621a927e99b || exit 1
mount --bind "$src" "$dst" || exit 1
sha256sum "$dst"
