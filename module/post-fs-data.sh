#!/system/bin/sh
MODDIR=${0%/*}
# The companion already owns the HWC mount. Never bind a second copy.
SUITE=/data/adb/modules/kpad_dp_suite
if [ -f "$SUITE/post-fs-data.sh" ] && [ ! -e "$SUITE/disable" ] && [ ! -e "$SUITE/remove" ]; then
 echo 'HWC provided by kpad_dp_suite' >"$MODDIR/yili_bind.log"
 exit 0
fi
SRC="$MODDIR/system/vendor/lib64/hw/hwcomposer.mtk_common.so"
DST="/vendor/lib64/hw/hwcomposer.mtk_common.so"
PATCHED=c6674ecc87480ad97eacbbb149469ebfec031396f129940baa8fe621a927e99b
# staging inside /dev (already tmpfs): mountinfo source shows neutral tmpfs, no /data/modules traces
STAGE="/dev/.hwcfix"
STAGED_SO="$STAGE/hwcomposer.mtk_common.so"
LOG="$MODDIR/yili_bind.log"

exec >"$LOG" 2>&1
echo "===== OPlusAutoHR Yili tmpfs bind $(date) ====="
echo "MODDIR=$MODDIR"

if [ ! -f "$SRC" ] || [ ! -f "$DST" ]; then
  echo "ERROR: source or target missing"
  exit 1
fi

# stage patched so into tmpfs
rm -rf "$STAGE"
mkdir -p "$STAGE"
cp "$SRC" "$STAGED_SO"
chcon u:object_r:vendor_file:s0 "$STAGED_SO" 2>/dev/null || true
chmod 644 "$STAGED_SO"
STAGED_HASH=$(sha256sum "$STAGED_SO" 2>/dev/null | awk '{print $1}')
echo "staged=$STAGED_HASH"
if [ "$STAGED_HASH" != "$PATCHED" ]; then
  echo "ERROR: staging hash mismatch"
  exit 1
fi

BEFORE=$(sha256sum "$DST" 2>/dev/null | awk '{print $1}')
echo "before=$BEFORE"

if [ "$BEFORE" != "$PATCHED" ]; then
  mount --bind "$STAGED_SO" "$DST" 2>/dev/null || toybox mount --bind "$STAGED_SO" "$DST" 2>/dev/null
  RC=$?
  echo "bind_rc=$RC"
fi

AFTER=$(sha256sum "$DST" 2>/dev/null | awk '{print $1}')
echo "after=$AFTER"

if [ "$AFTER" = "$PATCHED" ]; then
  echo "RESULT=OK"
  exit 0
fi

echo "RESULT=FAILED"
exit 1
