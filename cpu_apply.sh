#!/system/bin/sh
# CPU cpuset core masks and SystemUI / One UI Home core affinity for s5e8855

for g in background system-background; do
  p="/dev/cpuset/$g/cpus"
  if [ -e "$p" ]; then
    chmod 664 "$p" 2>/dev/null
    echo "0-3" > "$p" 2>/dev/null
  fi
done

for g in top-app foreground foreground-boost foreground_window; do
  p="/dev/cpuset/$g/cpus"
  if [ -e "$p" ]; then
    chmod 664 "$p" 2>/dev/null
    echo "0-7" > "$p" 2>/dev/null
    chmod 444 "$p" 2>/dev/null
  fi
done

for pkg in com.android.systemui com.sec.android.app.launcher; do
  for pid in $(pidof "$pkg"); do
    [ -n "$pid" ] && taskset -ap ff "$pid" >/dev/null 2>&1
  done
done

# ===== PERMANENT UFCC & CPU FREQ LOCK =====
UFC_DIR=/sys/devices/platform/exynos-ufcc/ufc
BIG_MAX=$(cat /sys/devices/system/cpu/cpu7/cpufreq/cpuinfo_max_freq 2>/dev/null)
LITTLE_MAX=$(cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq 2>/dev/null)

# 1. Lock UFCC hardware limits (BIG/MID and LITTLE)
if [ -d "$UFC_DIR" ]; then
    if [ -n "$BIG_MAX" ]; then
        chmod 644 "$UFC_DIR/cpufreq_max_limit" 2>/dev/null
        echo "$BIG_MAX" > "$UFC_DIR/cpufreq_max_limit" 2>/dev/null
        chmod 444 "$UFC_DIR/cpufreq_max_limit" 2>/dev/null
    fi
    if [ -n "$LITTLE_MAX" ]; then
        chmod 644 "$UFC_DIR/little_max_limit" 2>/dev/null
        echo "$LITTLE_MAX" > "$UFC_DIR/little_max_limit" 2>/dev/null
        chmod 444 "$UFC_DIR/little_max_limit" 2>/dev/null
    fi
fi

# 2. Lock individual scaling_max_freq for all 8 cores
for c in /sys/devices/system/cpu/cpu*/cpufreq; do
    MAX=$(cat $c/cpuinfo_max_freq 2>/dev/null)
    if [ -n "$MAX" ]; then
        chmod 644 "$c/scaling_max_freq" 2>/dev/null
        echo "$MAX" > "$c/scaling_max_freq" 2>/dev/null
        chmod 444 "$c/scaling_max_freq" 2>/dev/null
    fi
done
# ===========================================

# ===== ADDITIONAL CPU / PAGO / SYSBUSY TUNING =====
writev() {
  p="$1"; v="$2"; label="$3"
  [ -e "$p" ] || { echo "SKIP $label missing"; return; }
  if printf "%s\n" "$v" > "$p" 2>/dev/null; then
    a="$(cat "$p" 2>/dev/null | tr -d "\r")"
    [ "$a" = "$v" ] && echo "OK $label=$a" || echo "MISMATCH $label requested=$v readback=$a"
  else
    echo "FAIL $label"
  fi
}

PAGO=/sys/kernel/ems/pago
SYSBUSY=/sys/kernel/ems/sysbusy
IDLE=/sys/devices/system/cpu/cpuidle/current_governor

n=0
while [ "$n" -lt 30 ]; do
  [ -e "$PAGO/enable" ] && [ -e "$SYSBUSY/sysbusy_control" ] && [ -e "$IDLE" ] && break
  n=$((n+1))
  sleep 1
done

writev "$IDLE" halo cpuidle_governor

for g in dsu mif; do
  r="$PAGO/group_$g"
  writev "$r/bw_threshold" 2 "pago_${g}_bw_threshold"
  writev "$r/boost_threshold" 15 "pago_${g}_boost_threshold"
  writev "$r/force_boost_ms" 300 "pago_${g}_force_boost_ms"
  for d in 0 4 7; do
    writev "$r/domain$d/perf" 1 "pago_${g}_domain${d}_perf"
  done
done

writev "$PAGO/update_period" 1 pago_update_period
writev "$PAGO/enable" 1 pago_enable

for s in 0 1 2 3; do
  writev "$SYSBUSY/state$s/boost_duration" 0 "sysbusy_state${s}_boost_duration"
done
writev "$SYSBUSY/somac_interval" 1 sysbusy_somac_interval
writev "$SYSBUSY/sysbusy_control" 0 sysbusy_control

for P in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -w "$P/scaling_governor" ] || continue
  printf "performance\n" > "$P/scaling_governor" 2>/dev/null
  echo "[A56 PERF] $P governor: $(cat "$P/scaling_governor" 2>/dev/null)"
done
# ===== END ADDITIONAL TUNING =====
