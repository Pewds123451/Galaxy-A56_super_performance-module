#!/system/bin/sh
MODDIR=${0%/*}
LOG="$MODDIR/restore.log"
echo "A56 SUPER PERFORMANCE v2.0.0: no guessed rollback values are written." >> "$LOG"
echo "Disable/remove this module and reboot; runtime sysfs/proc values return to vendor boot-time defaults." >> "$LOG"
