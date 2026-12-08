#!/system/bin/sh
MODDIR=${0%/*}
sh "$MODDIR/restore.sh"
echo "Rollback note written. Reboot after disabling/removing this module."
