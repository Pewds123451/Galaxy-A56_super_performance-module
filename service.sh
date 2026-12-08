#!/system/bin/sh
MODDIR=${0%/*}
LOCK=/dev/a56_super_performance.lock
[ -d "$LOCK" ] && exit 0
mkdir "$LOCK" 2>/dev/null || exit 0

LOG="$MODDIR/super_performance.log"
: > "$LOG"
exec >>"$LOG" 2>&1

echo "===== A56 SUPER PERFORMANCE v2.1.0 $(date) ====="
N=0
while [ "$(getprop sys.boot_completed 2>/dev/null)" != "1" ]; do
  N=$((N+1))
  [ "$N" -ge 600 ] && { echo "Boot timeout; no tuning applied"; exit 0; }
  sleep 1
done

sleep 10

run_script() {
  f="$1"
  if [ -f "$MODDIR/$f" ]; then
    echo "--- $f ---"
    sh "$MODDIR/$f"
  else
    echo "SKIP missing script $f"
  fi
}

run_script thermal_apply.sh

run_script cpu_apply.sh
run_script cpu_experimental_apply.sh
run_script gpu_apply.sh
run_script display_apply.sh
( sleep 300; run_script storage_apply.sh ) &
run_script recent_apply.sh
run_script exynos1580_custom_optimizer.sh

run_script ram_apply.sh
echo "===== APPLY COMPLETE: ALL MODULES UNIFIED ====="

