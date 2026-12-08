#!/system/bin/sh
MODDIR=${0%/*}
LOG="$MODDIR/cpu_experimental_apply.log"
: > "$LOG"
exec >>"$LOG" 2>&1
writev() {
 p="$1"; v="$2"; label="$3"
 [ -e "$p" ] || { echo "SKIP $label missing ($p)"; return; }
 if printf '%s\n' "$v" > "$p" 2>/dev/null; then
  a="$(cat "$p" 2>/dev/null | tr -d '\r\n')"
  [ "$a" = "$v" ] && echo "OK $label=$a" || echo "MISMATCH $label requested=$v readback=$a"
 else echo "FAIL $label write ($p)"; fi
}
K=/proc/sys/kernel
writev "$K/sched_child_runs_first" 1 sched_child_runs_first
writev "$K/sched_energy_aware" 0 sched_energy_aware
writev "$K/sched_schedstats" 0 sched_schedstats
writev "$K/sched_util_clamp_min_rt_default" 1024 sched_util_clamp_min_rt_default
E=/sys/kernel/ems/emstune
writev "$E/sched_boost" 1 ems_sched_boost
writev "$E/adaptive_cap" 0 ems_adaptive_cap
writev "$E/sched_applaunch" 1 ems_sched_applaunch
writev "$E/capacity_fixup_mask" 0x70 ems_capacity_fixup_mask
writev "$E/capacity_fixup_name" UnityMain ems_capacity_fixup_name
writev "$E/capacity_fixup_val" 1024 ems_capacity_fixup_val
writev "$E/maxfreq_fixup_val" 2910000 ems_maxfreq_fixup_val
echo "Experimental scheduler/EMS payload finished."
