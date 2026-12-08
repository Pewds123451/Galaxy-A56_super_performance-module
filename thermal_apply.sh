#!/system/bin/sh
TRIPS="30000 75000 95000 125000 125000 125000 125000 125000"

for tz in /sys/class/thermal/thermal_zone*; do
  [ -d "$tz" ] || continue
  tname=$(cat "$tz/type" 2>/dev/null)
  case "$tname" in
    G3D|BIG|LITTLE|MID)
      idx=0
      for val in $TRIPS; do
        tp="$tz/trip_point_${idx}_temp"
        if [ -w "$tp" ]; then
          echo "$val" > "$tp" 2>/dev/null || true
        fi
        idx=$((idx + 1))
      done
      ;;
  esac
done

for d in /sys/devices/platform/BIG@10070000 /sys/devices/platform/MID@10070000; do
  [ -d "$d" ] || continue
  [ -w "$d/hotplug_in_temp" ] && echo "0" > "$d/hotplug_in_temp" 2>/dev/null || true
  [ -w "$d/hotplug_out_temp" ] && echo "0" > "$d/hotplug_out_temp" 2>/dev/null || true
done
