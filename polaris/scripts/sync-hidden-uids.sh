#!/system/bin/sh
CTL="/data/adb/ksu/bin/prio-uid-ctl"
[ -x "$CTL" ] || exit 0

(
    i=0
    while [ "$i" -lt 20 ]; do
        HMA_DIR=$(ls -d /data/misc/hide_my_applist_* 2>/dev/null | head -n 1)
        [ -n "$HMA_DIR" ] && [ -s "$HMA_DIR/preset_cache_v2.json" ] && break
        sleep 1
        i=$((i + 1))
    done
    [ -n "$HMA_DIR" ] || exit 0

    PKGS=$(
        {
            sed 's/"riskyPackageCache".*//' "$HMA_DIR/preset_cache_v2.json" 2>/dev/null
            sed 's/"scope".*//' "$HMA_DIR/config.json" 2>/dev/null
        } | tr '",[]{}:\n' '\n' | grep -E '^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z0-9_]+)+$' | sort -u
    )

    UIDS=""
    for p in $PKGS; do
        u=$(awk -v pkg="$p" '$1 == pkg && $2 >= 10000 { print $2; exit }' /data/system/packages.list 2>/dev/null)
        [ -n "$u" ] && UIDS="$UIDS $u"
    done
    UIDS=$(printf '%s\n' $UIDS | sort -nu | tr '\n' ' ')

    "$CTL" reset
    if [ -n "$UIDS" ]; then
        "$CTL" add $UIDS
    fi
) &
