#!/system/bin/sh

echo "===== RAM TWEAKS ====="
echo "Waiting 5 minutes..."
sleep 300

TARGET=100

if echo "$TARGET" > /proc/sys/vm/swappiness 2>/dev/null; then
    CURRENT=$(cat /proc/sys/vm/swappiness)
    [ "$CURRENT" = "$TARGET" ] \
        && echo "PASS: swappiness=$CURRENT" \
        || echo "FAIL: expected=$TARGET actual=$CURRENT"
else
    echo "FAIL: Unable to set swappiness"
fi

echo "===== RAM TWEAKS COMPLETE ====="
