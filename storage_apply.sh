#!/system/bin/sh
MODDIR="/data/adb/modules/a56_super_performance"
LOG="$MODDIR/storage_apply.log"

{
  echo "=== storage_apply start: $(date) ==="

  for d in /sys/block/sd*; do
    [ -d "$d/queue" ] || continue

    if [ -w "$d/queue/scheduler" ]; then
      echo none > "$d/queue/scheduler" 2>/dev/null
    fi

    if [ -w "$d/queue/read_ahead_kb" ]; then
      echo 256 > "$d/queue/read_ahead_kb" 2>/dev/null
    fi

    if [ -w "$d/queue/rq_affinity" ]; then
      echo 2 > "$d/queue/rq_affinity" 2>/dev/null
    fi
  done

  for d in /sys/block/sd*; do
    [ -d "$d/queue" ] || continue
    sched=$(cat "$d/queue/scheduler" 2>/dev/null)
    ra=$(cat "$d/queue/read_ahead_kb" 2>/dev/null)
    rq=$(cat "$d/queue/rq_affinity" 2>/dev/null)
    echo "$(basename "$d"): sched=$sched | ra=$ra | rq=$rq"
  done

  echo "=== storage_apply done ==="
} > "$LOG" 2>&1

cat "$LOG"
