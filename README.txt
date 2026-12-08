A56 SUPER PERFORMANCE v2.1.0 — OldZombie
Target: Samsung Galaxy A56 SM-A566B, Android 17, KernelSU.
Module ID: a56_super_performance (updates the existing module ID).

BASE
This build preserves the complete v2.0.0 CPU, GPU, recent-runtime and historical
40-write storage payloads. Those original scripts are carried forward unchanged.
The new display_apply.sh adds the display/touch settings listed below.

NEW IN v2.1.0 — DISPLAY / TOUCH
1. Samsung TSP game mode:
   /sys/devices/virtual/sec/tsp/cmd <- set_game_mode,1
   Previously accepted by the device as set_game_mode,1:OK.

2. Input booster level:
   /sys/class/input_booster/touch/level = 2
   /sys/class/input_booster/multitouch/level = 2

3. Confirmed input-booster tail values:
   /sys/class/input_booster/touch/tail = 700 2910000 2600000 1950000
   /sys/class/input_booster/multitouch/tail = 1200 2910000 2600000 1950000

4. SurfaceFlinger game frame-rate override:
   ksud resetprop ro.surface_flinger.game_default_frame_rate_override 120

5. Global ANGLE driver override:
   settings put global angle_gl_driver_all_angle 1

6. SGPU IFPO disable:
   /sys/kernel/gpu/sgpu_ifpo_disable = 1

7. Goodix touchscreen IRQ thread tuning (conditional):
   Thread: irq/532-goodix_ts
   SCHED_FIFO priority 50; task affinity CPUs 0-7.
   This is attempted only if the thread and chrt/taskset utilities are found.
   The log records the request/readback; missing thread/utilities are skipped.

IMPORTANT EXCLUSIONS
- Conflicting historical touch/multitouch HEAD values are not included.
- No unverified touchscreen scan-rate command or SIP mode.
- No framebuffer count or VSync phase changes.
- No panel refresh-rate forcing.
- No thermal trip points, thermal HAL, cooling devices, thermal limits,
  voltage controls, or other thermal settings are changed.
- Existing CPU policy frequencies/governors, AIO exclusions, and prior
  SystemUI/launcher affinity exclusions remain unchanged.
- EMS Game mode is requested once at boot; Samsung may later reset it.
- No watchdog or periodic writer is added.

VERIFY AFTER BOOT
Check:
  display_apply.log
  super_performance.log
  cpu_apply.log
  cpu_experimental_apply.log
  gpu_apply.log
  recent_apply.log
  storage_apply.log

Useful manual readbacks:
  cat /sys/class/input_booster/touch/level
  cat /sys/class/input_booster/multitouch/level
  cat /sys/class/input_booster/touch/tail
  cat /sys/class/input_booster/multitouch/tail
  settings get global angle_gl_driver_all_angle
  getprop ro.surface_flinger.game_default_frame_rate_override
  cat /sys/kernel/gpu/sgpu_ifpo_disable
  cat /sys/devices/virtual/sec/tsp/cmd

BOOT / ROLLBACK
The service waits for sys.boot_completed=1 and applies each script once.
restore.sh does not write guessed original values. Disable/remove the module
and reboot to return runtime sysfs/proc settings to boot-time defaults.
