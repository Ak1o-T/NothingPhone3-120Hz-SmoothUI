#!/system/bin/sh
MODDIR="${0%/*}"
[ -z "$MODDIR" ] && MODDIR="/data/adb/modules/nt_display_refresh"

# Load persistent user config (managed via KernelSU WebUI)
ANIM_SCALE="0.85"
REFRESH_MODE="1"
READ_AHEAD_KB="256"
SWAPPINESS="60"
[ -f "$MODDIR/config.conf" ] && . "$MODDIR/config.conf"

# 1. Ensure vendor refresh rate config bind mount
TARGET="/vendor/etc/display_refresh_rate_config.json"
SOURCE="$MODDIR/display_refresh_rate_config.json"
if [ -f "$SOURCE" ] && [ -f "$TARGET" ]; then
    mount | grep -q "$TARGET" || mount -o bind "$SOURCE" "$TARGET"
fi

# Wait for boot completion
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 2
done

# 2. Ensure NtOnlineConfig database is present, owned by system, and unlocked (-i)
DB_TARGET="/data/user_de/0/com.nothing.proxy/databases/NtOnlineConfig"
DB_SOURCE="$MODDIR/NtOnlineConfig"

if [ -f "$DB_SOURCE" ] && [ -d "/data/user_de/0/com.nothing.proxy/databases" ]; then
    chattr -i "$DB_TARGET" 2>/dev/null
    if [ ! -f "$DB_TARGET" ]; then
        cp -f "$DB_SOURCE" "$DB_TARGET"
        chown system:system "$DB_TARGET"
        chmod 660 "$DB_TARGET"
        rm -f "${DB_TARGET}-journal" "${DB_TARGET}-wal" "${DB_TARGET}-shm"
    fi
fi

# 3. Apply refresh rate profile (1 = High 120Hz + LTPO, 0 = Dynamic)
# Keep min_refresh_rate unset/0.0 to avoid DisplayModeDirector vote conflicts and preserve LTPO idle drop
settings put global display_refresh_rate_mode "$REFRESH_MODE" 2>/dev/null
settings put system display_refresh_rate_mode "$REFRESH_MODE" 2>/dev/null
settings put system peak_refresh_rate 120.0 2>/dev/null
settings put system min_refresh_rate 0.0 2>/dev/null
device_config put display high_refresh_rate_blacklist "" 2>/dev/null

# 4. Smooth UI 120Hz & Live Blur scheduler headroom
echo 15 > /dev/cpuctl/top-app/cpu.uclamp.min 2>/dev/null
echo 10 > /dev/cpuctl/foreground_window/cpu.uclamp.min 2>/dev/null
echo 10 > /dev/cpuctl/nt_foreground/cpu.uclamp.min 2>/dev/null
echo 5  > /dev/cpuctl/foreground/cpu.uclamp.min 2>/dev/null

setprop debug.sf.disable_client_composition_cache 0 2>/dev/null
setprop debug.sf.auto_latch_unsignaled 1 2>/dev/null

# 5. Animation scales (never 0, so NothingBlurIcons/Shortcuts ValueAnimators stay smooth)
settings put global window_animation_scale "$ANIM_SCALE" 2>/dev/null
settings put global transition_animation_scale "$ANIM_SCALE" 2>/dev/null
settings put global animator_duration_scale "$ANIM_SCALE" 2>/dev/null

# 6. Memory & ZRAM tuning
echo "$SWAPPINESS" > /proc/sys/vm/swappiness 2>/dev/null

if [ -f /sys/block/zram0/comp_algorithm ] && ! grep -q '\[lz4\]' /sys/block/zram0/comp_algorithm 2>/dev/null; then
    # Only swapoff/recreate if zram0 has minimal data (< 512MB) to avoid boot stalls
    zram_used=$(awk 'NR==2 {print $4}' /proc/swaps 2>/dev/null)
    if [ -z "$zram_used" ] || [ "$zram_used" -lt 524288 ]; then
        zram_size=$(cat /sys/block/zram0/disksize 2>/dev/null)
        [ -z "$zram_size" ] && zram_size=9663676416
        if swapoff /dev/block/zram0 2>/dev/null; then
            echo 1 > /sys/block/zram0/reset 2>/dev/null
            echo lz4 > /sys/block/zram0/comp_algorithm 2>/dev/null
            echo "$zram_size" > /sys/block/zram0/disksize 2>/dev/null
            mkswap /dev/block/zram0 >/dev/null 2>&1
            swapon /dev/block/zram0 2>/dev/null
        fi
    fi
fi

apply_read_ahead() {
    for q in /sys/block/sd*/queue/read_ahead_kb; do
        [ -f "$q" ] && echo "$READ_AHEAD_KB" > "$q" 2>/dev/null
    done
}
apply_read_ahead

# 7. Delayed post-boot pass: re-enforce UFS read_ahead_kb (after vendor init resets) & AOT 'speed'
(
    sleep 20
    apply_read_ahead
    for pkg in com.nothing.launcher com.android.systemui com.nothing.bluricons com.nothing.blurshortcuts; do
        if pm path "$pkg" >/dev/null 2>&1; then
            if ! dumpsys package "$pkg" 2>/dev/null | grep -E "arm64:.*status=speed\]" >/dev/null 2>&1; then
                cmd package compile -m speed -f "$pkg" >/dev/null 2>&1
            fi
        fi
    done
) &
