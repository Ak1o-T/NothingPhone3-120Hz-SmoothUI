SKIPUNZIP=0

# Ensure overlay directories exist
mkdir -p "$MODPATH/vendor/etc"
mkdir -p "$MODPATH/system/vendor/etc"

cp -f "$MODPATH/display_refresh_rate_config.json" "$MODPATH/vendor/etc/display_refresh_rate_config.json"
cp -f "$MODPATH/display_refresh_rate_config.json" "$MODPATH/system/vendor/etc/display_refresh_rate_config.json"

# Deploy NtOnlineConfig (protected by SQLite trigger nt_lock_refresh_rate, NEVER chattr +i)
DB_TARGET="/data/user_de/0/com.nothing.proxy/databases/NtOnlineConfig"
if [ -f "$MODPATH/NtOnlineConfig" ] && [ -d "/data/user_de/0/com.nothing.proxy/databases" ]; then
    chattr -i "$DB_TARGET" 2>/dev/null
    [ -f "$DB_TARGET" ] && [ ! -f "${DB_TARGET}.bak" ] && cp -f "$DB_TARGET" "${DB_TARGET}.bak"
    cp -f "$MODPATH/NtOnlineConfig" "$DB_TARGET"
    chown system:system "$DB_TARGET"
    chmod 660 "$DB_TARGET"
    rm -f "${DB_TARGET}-journal" "${DB_TARGET}-wal" "${DB_TARGET}-shm"
fi

# Preserve existing user config if upgrading
if [ -f "/data/adb/modules/nt_display_refresh/config.conf" ] && [ ! -f "$MODPATH/config.conf" ]; then
    cp -f "/data/adb/modules/nt_display_refresh/config.conf" "$MODPATH/config.conf"
fi

set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
set_perm "$MODPATH/system.prop" 0 0 0644
set_perm "$MODPATH/display_refresh_rate_config.json" 0 0 0644
set_perm "$MODPATH/NtOnlineConfig" 0 0 0644
[ -d "$MODPATH/webroot" ] && set_perm_recursive "$MODPATH/webroot" 0 0 0755 0644
