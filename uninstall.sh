#!/system/bin/sh
# Clean uninstall script for Nothing Display 120Hz & Smooth UI

TARGET="/vendor/etc/display_refresh_rate_config.json"
umount "$TARGET" 2>/dev/null

# Restore original NtOnlineConfig database from backup if available
DB_TARGET="/data/user_de/0/com.nothing.proxy/databases/NtOnlineConfig"
chattr -i "$DB_TARGET" 2>/dev/null
if [ -f "${DB_TARGET}.bak" ]; then
    mv -f "${DB_TARGET}.bak" "$DB_TARGET"
    chown system:system "$DB_TARGET"
    chmod 660 "$DB_TARGET"
    rm -f "${DB_TARGET}-journal" "${DB_TARGET}-wal" "${DB_TARGET}-shm"
fi

# Restore stock display and animation settings
settings put global display_refresh_rate_mode 0 2>/dev/null
settings put system display_refresh_rate_mode 0 2>/dev/null
settings delete system min_refresh_rate 2>/dev/null
settings put global window_animation_scale 1.0 2>/dev/null
settings put global transition_animation_scale 1.0 2>/dev/null
settings put global animator_duration_scale 1.0 2>/dev/null
