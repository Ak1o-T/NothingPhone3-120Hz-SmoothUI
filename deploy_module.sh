#!/bin/bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION=$(grep '^version=' "$DIR/module.prop" | cut -d= -f2)
REL_DIR="$DIR/releases"
OUT_ZIP="$REL_DIR/NothingDisplayOptimizer-${VERSION}.zip"

BUILD_ONLY=0
for arg in "$@"; do
    case "$arg" in
        --build-only|-b) BUILD_ONLY=1 ;;
    esac
done

echo "=== Nothing Display 120Hz & Smooth UI (${VERSION}) ==="

echo "[1/4] Syncing overlay copies & packaging flashable zip..."
mkdir -p "$REL_DIR" "$DIR/vendor/etc" "$DIR/system/vendor/etc" /home/ak1o/Projects/Android/RootModules
cp -f "$DIR/display_refresh_rate_config.json" "$DIR/vendor/etc/display_refresh_rate_config.json"
cp -f "$DIR/display_refresh_rate_config.json" "$DIR/system/vendor/etc/display_refresh_rate_config.json"

cd "$DIR"
rm -f "$OUT_ZIP"
zip -r9 "$OUT_ZIP" \
    module.prop \
    system.prop \
    post-fs-data.sh \
    service.sh \
    uninstall.sh \
    customize.sh \
    display_refresh_rate_config.json \
    NtOnlineConfig \
    webroot/ \
    system/ \
    vendor/ >/dev/null

cp -f "$OUT_ZIP" /home/ak1o/Projects/Android/RootModules/
echo "  -> Built: $OUT_ZIP ($(du -h "$OUT_ZIP" | cut -f1))"

if [ "$BUILD_ONLY" -eq 1 ]; then
    echo "=== Build-only complete! ==="
    exit 0
fi

if ! command -v adb >/dev/null 2>&1 || ! adb get-state >/dev/null 2>&1; then
    echo "Notice: No connected ADB device found. Flash $OUT_ZIP manually in KernelSU or reconnect ADB."
    exit 0
fi

echo "[2/4] Preparing target directories on device..."
adb shell "su -c 'mkdir -p /data/adb/modules/nt_display_refresh/vendor/etc /data/adb/modules/nt_display_refresh/system/vendor/etc /data/adb/modules/nt_display_refresh/webroot'"

echo "[3/4] Pushing module files..."
adb push "$DIR/module.prop" /data/local/tmp/nt_disp_module.prop >/dev/null
adb push "$DIR/system.prop" /data/local/tmp/nt_disp_system.prop >/dev/null
adb push "$DIR/post-fs-data.sh" /data/local/tmp/nt_disp_post-fs-data.sh >/dev/null
adb push "$DIR/service.sh" /data/local/tmp/nt_disp_service.sh >/dev/null
adb push "$DIR/uninstall.sh" /data/local/tmp/nt_disp_uninstall.sh >/dev/null
adb push "$DIR/display_refresh_rate_config.json" /data/local/tmp/nt_disp_config.json >/dev/null
adb push "$DIR/NtOnlineConfig" /data/local/tmp/nt_disp_db >/dev/null
adb push "$DIR/webroot/index.html" /data/local/tmp/nt_disp_webui.html >/dev/null

echo "[4/4] Installing and applying..."
adb shell "su -c '
MOD=/data/adb/modules/nt_display_refresh
mv -f /data/local/tmp/nt_disp_module.prop \"\$MOD/module.prop\"
mv -f /data/local/tmp/nt_disp_system.prop \"\$MOD/system.prop\"
mv -f /data/local/tmp/nt_disp_post-fs-data.sh \"\$MOD/post-fs-data.sh\"
mv -f /data/local/tmp/nt_disp_service.sh \"\$MOD/service.sh\"
mv -f /data/local/tmp/nt_disp_uninstall.sh \"\$MOD/uninstall.sh\"
mv -f /data/local/tmp/nt_disp_config.json \"\$MOD/display_refresh_rate_config.json\"
mv -f /data/local/tmp/nt_disp_db \"\$MOD/NtOnlineConfig\"
mv -f /data/local/tmp/nt_disp_webui.html \"\$MOD/webroot/index.html\"

cp -f \"\$MOD/display_refresh_rate_config.json\" \"\$MOD/vendor/etc/display_refresh_rate_config.json\"
cp -f \"\$MOD/display_refresh_rate_config.json\" \"\$MOD/system/vendor/etc/display_refresh_rate_config.json\"

chmod 755 \"\$MOD\"/*.sh
chmod 644 \"\$MOD/module.prop\" \"\$MOD/system.prop\" \"\$MOD\"/*.json \"\$MOD/NtOnlineConfig\" \"\$MOD/webroot/index.html\"
chmod 644 \"\$MOD/vendor/etc\"/*.json \"\$MOD/system/vendor/etc\"/*.json

# Apply bind mount immediately
mount | grep -q \"/vendor/etc/display_refresh_rate_config.json\" || mount -o bind \"\$MOD/display_refresh_rate_config.json\" /vendor/etc/display_refresh_rate_config.json

# Deploy NtOnlineConfig without chattr +i (protected by SQLite trigger)
DB_TARGET=\"/data/user_de/0/com.nothing.proxy/databases/NtOnlineConfig\"
chattr -i \"\$DB_TARGET\" 2>/dev/null
[ -f \"\$DB_TARGET\" ] && [ ! -f \"\${DB_TARGET}.bak\" ] && cp -f \"\$DB_TARGET\" \"\${DB_TARGET}.bak\"
cp -f \"\$MOD/NtOnlineConfig\" \"\$DB_TARGET\"
chown system:system \"\$DB_TARGET\"
chmod 660 \"\$DB_TARGET\"
rm -f \"\${DB_TARGET}-journal\" \"\${DB_TARGET}-wal\" \"\${DB_TARGET}-shm\"

# Apply live runtime settings & AOT
sh \"\$MOD/service.sh\"
'"

echo "=== Nothing Display 120Hz & Smooth UI (${VERSION}) deployed successfully! ==="
