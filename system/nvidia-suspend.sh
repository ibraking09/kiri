#!/usr/bin/env bash
# 霧 KIRI — NVIDIA suspend/resume: use NVIDIA's own sleep services instead of the driver's
# in-kernel suspend notifiers.
#
#   sudo system/nvidia-suspend.sh            write the modprobe option, enable the services
#   sudo system/nvidia-suspend.sh --undo     remove the option, disable the services
#        system/nvidia-suspend.sh --status   show what is configured and what the loaded driver uses
#
# Why: with the CachyOS default (NVreg_UseKernelSuspendNotifiers=1, services disabled), waking
# from suspend on the RTX 5070 / driver 620.85 left Hyprland unable to draw: nvidia-drm logged
# "Failed to register auto-value-update ... sync FD semaphore surface", the compositor kept
# answering hyprctl but never presented another frame (frozen lock screen, no cursor).
# The service path saves video memory to a file before sleep (in /var/tmp, on disk, not the
# RAM-backed /tmp) and switches VTs around it, so the compositor re-acquires the display on wake.
#
# Takes effect after a reboot (the nvidia module reads its options when it loads; it is not in
# the initramfs here, so no mkinitcpio run is needed).
set -euo pipefail

CONF=/etc/modprobe.d/nvidia-suspend.conf
SERVICES=(nvidia-suspend.service nvidia-resume.service nvidia-hibernate.service)
TMPDIR_VRAM=/var/tmp
MODE="${1:-apply}"

status() {
    echo "modprobe option file ($CONF):"
    if [[ -f "$CONF" ]]; then sed 's/^/  /' "$CONF"; else echo "  (absent)"; fi
    echo "services:"
    for s in "${SERVICES[@]}"; do printf '  %-26s %s\n' "$s" "$(systemctl is-enabled "$s" 2>/dev/null || true)"; done
    echo "loaded driver uses:"
    if [[ -r /proc/driver/nvidia/params ]]; then
        grep -E '^(PreserveVideoMemoryAllocations|UseKernelSuspendNotifiers|TemporaryFilePath):' \
            /proc/driver/nvidia/params | sed 's/^/  /'
    else
        echo "  (nvidia module not loaded)"
    fi
}

case "$MODE" in
    --status) status; exit 0 ;;
    apply|--undo) ;;
    *) echo "usage: sudo $0 [--undo] | $0 --status" >&2; exit 2 ;;
esac
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

if [[ "$MODE" == "--undo" ]]; then
    systemctl disable "${SERVICES[@]}" 2>/dev/null || true
    rm -f "$CONF"
    echo "removed $CONF, disabled ${SERVICES[*]}"
    echo "reboot to return to the driver's in-kernel suspend handling"
    exit 0
fi

# ---- checks
for s in "${SERVICES[@]}"; do
    systemctl cat "$s" >/dev/null 2>&1 || { echo "missing $s (nvidia-utils not installed?)" >&2; exit 1; }
done
[[ -d "$TMPDIR_VRAM" ]] || { echo "missing $TMPDIR_VRAM" >&2; exit 1; }
fstype="$(findmnt -no FSTYPE --target "$TMPDIR_VRAM")"
[[ "$fstype" != tmpfs ]] || { echo "$TMPDIR_VRAM is tmpfs: video memory would be saved to RAM; pick a disk path" >&2; exit 1; }
vram_mib="$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | head -1 || echo 0)"
avail_mib="$(df -BM --output=avail "$TMPDIR_VRAM" | tail -1 | tr -dc 0-9)"
if (( vram_mib > 0 && avail_mib < vram_mib + 1024 )); then
    echo "$TMPDIR_VRAM has ${avail_mib} MiB free; the GPU has ${vram_mib} MiB to save: refusing" >&2; exit 1
fi

# ---- apply
cat > "$CONF" <<EOF
# KIRI (system/nvidia-suspend.sh): NVIDIA's sleep services save and restore video memory,
# instead of the driver's in-kernel suspend notifiers. Undo: sudo system/nvidia-suspend.sh --undo
options nvidia NVreg_PreserveVideoMemoryAllocations=1 NVreg_UseKernelSuspendNotifiers=0 NVreg_TemporaryFilePath=$TMPDIR_VRAM
EOF
echo "wrote $CONF"
systemctl enable "${SERVICES[@]}" 2>&1 | sed 's/^/  /'
echo "enabled ${SERVICES[*]}"
echo
echo "Reboot, then check:  system/nvidia-suspend.sh --status"
echo "(UseKernelSuspendNotifiers should read 0 and TemporaryFilePath \"$TMPDIR_VRAM\")"
