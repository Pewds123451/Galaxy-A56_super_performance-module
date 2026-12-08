#!/system/bin/sh
MODDIR=${0%/*}
LOG="$MODDIR/gpu_apply.log"
: > "$LOG"
exec >>"$LOG" 2>&1

GPU=/sys/devices/platform/10e00000.sgpu/devfreq/10e00000.sgpu
IF="$GPU/interface"
POLL=/sys/class/devfreq/10e00000.sgpu/polling_ms
MIF=/sys/class/devfreq/17000010.devfreq_mif
INT=/sys/class/devfreq/17000020.devfreq_int
INTCAM=/sys/class/devfreq/17000070.devfreq_intcam
SGPU_GOV_NODE=/sys/kernel/gpu/gpu_governor
SGPU_AVAIL_GOV=/sys/kernel/gpu/gpu_available_governor

writev() {
  p="$1"; v="$2"; label="$3"
  [ -e "$p" ] || { echo "SKIP $label missing ($p)"; return; }
  if printf "%s\n" "$v" > "$p" 2>/dev/null; then
    a="$(cat "$p" 2>/dev/null | tr "\n" " " | sed "s/[[:space:]]*$//")"
    echo "OK $label requested=[$v] readback=[$a]"
  else
    echo "FAIL $label write ($p)"
  fi
}

force_gov() {
  G="$1"; AV="$2"; pref="$3"; fallback="$4"; label="$5"
  [ -e "$G" ] || { echo "SKIP ${label}_governor missing ($G)"; return; }
  target="$pref"
  if [ -r "$AV" ] && ! grep -qw "$pref" "$AV" 2>/dev/null; then
    if [ -n "$fallback" ] && grep -qw "$fallback" "$AV" 2>/dev/null; then
      target="$fallback"
      echo "WARN ${label}_governor $pref unsupported; falling back to $fallback ($(cat "$AV" 2>/dev/null))"
    else
      echo "SKIP ${label}_governor $pref unsupported ($(cat "$AV" 2>/dev/null))"
      return
    fi
  fi
  if printf "%s\n" "$target" > "$G" 2>/dev/null; then
    a="$(cat "$G" 2>/dev/null | tr -d "\r\n")"
    [ "$a" = "$target" ] && echo "OK ${label}_governor=$a" || echo "MISMATCH ${label}_governor requested=$target readback=$a"
  else
    echo "FAIL ${label}_governor write ($G)"
  fi
}

set_devfreq_perf() {
  D="$1"; label="$2"
  [ -d "$D" ] || { echo "SKIP ${label}_devfreq missing ($D)"; return; }
  force_gov "$D/governor" "$D/available_governors" "performance" "" "$label"
}

pin_devfreq_max() {
  D="$1"; F="$2"; label="$3"
  if [ ! -d "$D" ]; then
    echo "SKIP ${label}_devfreq missing ($D)"
    return 1
  fi
  printf "%s\n" "$F" > "$D/max_freq" 2>/dev/null || echo "WARN ${label}_max_freq write failed ($F)"
  printf "%s\n" "$F" > "$D/min_freq" 2>/dev/null || echo "WARN ${label}_min_freq write failed ($F)"
  echo "[A56 PERF] $label ($D): min=$(cat "$D/min_freq" 2>/dev/null) max=$(cat "$D/max_freq" 2>/dev/null) cur=$(cat "$D/cur_freq" 2>/dev/null)"
}

writev /sys/kernel/gpu/sgpu_ifpo_disable 1 sgpu_ifpo_disable

n=0
while [ ! -e "$IF/max_thresholds" ] || [ ! -e "$IF/highspeed" ]; do
  n=$((n+1))
  [ "$n" -ge 300 ] && break
  sleep 1
done

if [ -e "$IF/max_thresholds" ]; then
  writev "$IF/max_thresholds" "1 252000:2 450000:3 648000:4 750000:5" max_thresholds
  writev "$IF/min_thresholds" "0 252000:80 450000:90 750000:95" min_thresholds
  writev "$IF/downstay_times" 3 downstay_times
  writev "$IF/valid_time" 2 valid_time
  writev "$IF/wakeup" 1 wakeup
  writev "$IF/utilization_source" hw_counter utilization_source
  writev "$IF/power_ratio" 100 power_ratio
  writev "$IF/highspeed" "1300000 0 0" highspeed
else
  echo "SKIP SGPU interface missing after 300s ($IF)"
fi

writev "$POLL" 1 sgpu_polling_ms
set_devfreq_perf "$MIF" mif
set_devfreq_perf "$INT" int
set_devfreq_perf "$INTCAM" intcam

writev "$MIF/min_freq" 421000 mif_min_freq
writev "$INT/min_freq" 178000 int_min_freq
writev "$INTCAM/min_freq" 178000 intcam_min_freq

# === SELECTIVE EXYNOS DEVFREQ GOVERNORS ===
for D in /sys/class/devfreq/*; do
    [ -d "$D" ] || continue
    N=${D##*/}
    [ "$N" = "10e00000.sgpu" ] && continue
    G="$D/governor"
    A="$D/available_governors"
    [ -w "$G" ] && [ -r "$A" ] || continue

    case "$N" in
        17000010.devfreq_mif|17000020.devfreq_int|17000060.devfreq_disp|170000c0.devfreq_icpu)
            TARGET=performance ;;
        *) TARGET=nop ;;
    esac

    if grep -qw "$TARGET" "$A"; then
        if printf '%s\n' "$TARGET" > "$G" 2>/dev/null; then
            echo "[A56 DEVFREQ] $N: $(cat "$G")"
        else
            echo "[A56 DEVFREQ] FAIL $N"
        fi
    else
        echo "[A56 DEVFREQ] UNSUPPORTED $N: $TARGET"
    fi
done

# === SAMSUNG GPU CLOCK BOOST ===
writev /sys/kernel/gpu/gpu_cl_boost_disable 0 gpu_cl_boost_disable

echo "===== GPU AGGRESSIVE PROFILE FINISHED ====="

# A56 SAMSUNG GPU GOVERNOR: interactive
if [ -e "$SGPU_GOV_NODE" ] &&
   grep -qw interactive "$SGPU_AVAIL_GOV"; then
    ( sleep 300; writev "$SGPU_GOV_NODE" interactive samsung_gpu_governor ) &
else
    echo "SKIP Samsung GPU interactive governor unsupported"
fi
