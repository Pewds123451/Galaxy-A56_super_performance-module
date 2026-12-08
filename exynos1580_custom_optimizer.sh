#!/system/bin/sh
MODDIR=${0%/*}
LOG="$MODDIR/exynos1580_custom_optimizer.log"
: > "$LOG"
exec >>"$LOG" 2>&1

apply_prop() {
  k="$1"; v="$2"
  if setprop "$k" "$v" >/dev/null 2>&1; then
    a="$(getprop "$k" 2>/dev/null | tr -d '\r\n')"
    [ "$a" = "$v" ] && echo "OK $k=$a" || echo "MISMATCH $k requested=$v readback=$a"
  else
    echo "FAIL setprop $k=$v"
  fi
}

apply_prop touch.pressure.scale 0.001
apply_prop persist.sys.scrolling.friction 0
apply_prop windowsmgr.max_events_per_sec 600

echo "Exynos 1580 aggressive input/touch properties applied."
