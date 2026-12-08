#!/system/bin/sh
MODDIR=${0%/*}
LOG="$MODDIR/display_apply.log"
: > "$LOG"
exec >>"$LOG" 2>&1

writev() {
  p="$1"; v="$2"; label="$3"
  [ -e "$p" ] || { echo "SKIP $label missing ($p)"; return; }
  [ -w "$p" ] || { echo "SKIP $label not-writable ($p)"; return; }
  if printf '%s\n' "$v" > "$p" 2>/dev/null; then
    a="$(cat "$p" 2>/dev/null | tr -d '\r\n')"
    [ "$a" = "$v" ] && echo "OK $label=$a" || echo "MISMATCH $label requested=$v readback=$a"
  else
    echo "FAIL $label write"
  fi
}

echo "===== DISPLAY / TOUCH AGGRESSIVE PROFILE ====="


# if command -v settings >/dev/null 2>&1; then
#   # settings put global angle_gl_driver_all_angle 1 >/dev/null 2>&1
#   # a="$(settings get global angle_gl_driver_all_angle 2>/dev/null)"
#   # [ "$a" = 1 ] && echo "OK angle_gl_driver_all_angle=$a" || echo "MISMATCH angle_gl_driver_all_angle readback=$a"
# else
#   echo "SKIP settings command unavailable; ANGLE global setting not set"
# fi

writev /sys/class/input_booster/touch/level 2 touch_level
writev /sys/class/input_booster/multitouch/level 2 multitouch_level
writev /sys/class/input_booster/touch/head "5000 2910000 2600000 1950000" touch_head
writev /sys/class/input_booster/touch/tail "5000 2910000 2600000 1950000" touch_tail
writev /sys/class/input_booster/multitouch/head "5000 2910000 2600000 1950000" multitouch_head
writev /sys/class/input_booster/multitouch/tail "5000 2910000 2600000 1950000" multitouch_tail
writev /sys/kernel/gpu/sgpu_ifpo_disable 1 sgpu_ifpo_disable


echo "===== DISPLAY / TOUCH AGGRESSIVE PROFILE FINISHED ====="



# Apply uclamp settings after Android boot settles so init does not overwrite them
(
  n=0
  while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$n" -lt 60 ]; do
    n=$((n+1))
    sleep 1
  done
  # Keep 120Hz active and enable low-latency SurfaceFlinger composition
  settings put system min_refresh_rate 120.0 2>/dev/null
  settings put system peak_refresh_rate 120.0 2>/dev/null
  resetprop debug.sf.enable_adpf_cpu_hint true 2>/dev/null
  resetprop debug.sf.disable_backpressure 1 2>/dev/null
  resetprop debug.sf.enable_gl_backpressure false 2>/dev/null
  resetprop debug.sf.predict_hwc_composition_strategy 1 2>/dev/null
  sleep 15

  for g in top-app foreground; do
    [ -w "/dev/cpuctl/$g/cpu.uclamp.latency_sensitive" ] && printf '1\n' > "/dev/cpuctl/$g/cpu.uclamp.latency_sensitive" 2>/dev/null
    [ -w "/dev/cpuctl/$g/cpu.uclamp.min" ] && printf '40\n' > "/dev/cpuctl/$g/cpu.uclamp.min" 2>/dev/null
  done
) &

# Game default frame rate override
ksud resetprop ro.surface_flinger.game_default_frame_rate_override 120
