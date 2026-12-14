#!/usr/bin/env bash
# 霧 KIRI — the two data SSDs: one btrfs filesystem each, mounted from fstab.
#
#   sudo system/setup-data-disks.sh            erase + format both, add fstab entries, mount
#   sudo system/setup-data-disks.sh --fstab    only (re)add fstab entries + mount (disks already formatted)
#   sudo system/setup-data-disks.sh --undo     remove the fstab entries and scrub timers, unmount
#                                              (the filesystems and their data are left alone)
#
# Layout per disk: GPT, one partition "<LABEL>", btrfs "<LABEL>", subvolume @ mounted at
# /mnt/<LABEL>. Disks are picked by model (/dev/disk/by-id), never by sdX/nvmeN;
# if a model matches no disk, or more than one, the script stops.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

DISKS=(   # by-id pattern                    label      mount point
  "nvme-Samsung_SSD_970_PRO_512GB_*  NVME-SSD  /mnt/NVME-SSD"
  "ata-Samsung_SSD_860_PRO_512GB_*   SATA-SSD  /mnt/SATA-SSD"
)
# noatime, compress=zstd:1: as on the system disk. ssd, discard=async, space_cache=v2 are
# automatic. nofail + device timeout: a missing disk never blocks boot. x-gvfs-show: listed
# in Thunar's sidebar.
OPTS="subvol=/@,noatime,compress=zstd:1,nofail,x-systemd.device-timeout=10s,x-gvfs-show"
OWNER="${SUDO_USER:-root}"
STAMP="$(date +%Y%m%d-%H%M%S)"
MODE="${1:-full}"

fstab_add() {   # <uuid> <mount point>
    if grep -qE "^[^#]*[[:space:]]$2[[:space:]]" /etc/fstab; then echo "  fstab already has $2"; return; fi
    [[ -f /etc/fstab.kiri-bak-$STAMP ]] || cp -a /etc/fstab "/etc/fstab.kiri-bak-$STAMP"
    printf '# KIRI data disk: %s\n%-41s %-14s btrfs   %s 0 0\n' "$2" "UUID=$1" "$2" "$OPTS" >> /etc/fstab
    echo "  fstab: added $2 (backup /etc/fstab.kiri-bak-$STAMP)"
}
timer() { echo "btrfs-scrub@$(systemd-escape -p "$1").timer"; }

if [[ "$MODE" == "--undo" ]]; then
    cp -a /etc/fstab "/etc/fstab.kiri-bak-$STAMP"
    for row in "${DISKS[@]}"; do
        read -r _ _ mnt <<< "$row"
        systemctl disable --now "$(timer "$mnt")" 2>/dev/null || true
        umount "$mnt" 2>/dev/null || true
        sed -i "\|^# KIRI data disk: $mnt\$|{N;d}" /etc/fstab     # the marker line and the entry under it
        echo "removed $mnt"
    done
    systemctl daemon-reload
    echo "fstab backup: /etc/fstab.kiri-bak-$STAMP"; exit 0
fi

find_disk() {   # <by-id pattern> → the one matching whole disk
    local f real seen="" name=""
    for f in /dev/disk/by-id/$1; do
        [[ -b "$f" && ! "$f" =~ -part[0-9]+$ ]] || continue
        real="$(readlink -f "$f")"
        if [[ -z "$seen" ]]; then seen="$real"; name="${f##*/}"
        elif [[ "$real" != "$seen" ]]; then echo "more than one disk matches $1: refusing" >&2; return 1; fi
    done
    [[ -n "$name" ]] || { echo "not found: $1" >&2; return 1; }
    echo "$name"
}
for i in "${!DISKS[@]}"; do
    read -r pattern label mnt <<< "${DISKS[$i]}"
    id="$(find_disk "$pattern")"
    DISKS[$i]="$id $label $mnt"
done

# ---- checks (nothing is changed until every disk passes and you confirm)
for row in "${DISKS[@]}"; do
    read -r id label mnt <<< "$row"
    dev="/dev/disk/by-id/$id"
    [[ -b "$dev" ]] || { echo "not found: $dev" >&2; exit 1; }
    real="$(readlink -f "$dev")"
    if [[ "$MODE" == "full" ]]; then
        if lsblk -nro MOUNTPOINTS "$real" | grep -q .; then echo "$real ($id) has something mounted: refusing" >&2; exit 1; fi
        parts="$(lsblk -nro TYPE "$real" | grep -c part || true)"
        (( parts == 0 )) || { echo "$real ($id) already has $parts partition(s): refusing (erase it yourself first if that's intended)" >&2; exit 1; }
        # anything but an (empty) partition table is a reason to stop
        sigs="$(wipefs -O TYPE --noheadings "$real" | grep -vxE 'PMBR|gpt' || true)"
        [[ -z "$sigs" ]] || { echo "$real ($id) has data signatures ($sigs): refusing" >&2; exit 1; }
    fi
done

if [[ "$MODE" == "full" ]]; then
    echo "These disks will be ERASED and formatted as btrfs:"
    for row in "${DISKS[@]}"; do
        read -r id label mnt <<< "$row"
        printf '  %-10s %-8s %s  →  %s\n' "$(readlink -f /dev/disk/by-id/$id)" "$(lsblk -dnro SIZE /dev/disk/by-id/$id)" "$id" "$mnt"
    done
    read -rp "Type ERASE to continue: " ok
    [[ "$ok" == "ERASE" ]] || { echo "cancelled"; exit 1; }
fi

for row in "${DISKS[@]}"; do
    read -r id label mnt <<< "$row"
    dev="/dev/disk/by-id/$id"; part="$dev-part1"
    echo "== $label"
    if [[ "$MODE" == "full" ]]; then
        printf 'label: gpt\ntype=L, name="%s"\n' "$label" | sfdisk --quiet --wipe always --wipe-partitions always "$dev"
        udevadm settle; for _ in $(seq 20); do [[ -b "$part" ]] && break; sleep 0.25; done
        mkfs.btrfs -q -f -L "$label" "$part"
        tmp="$(mktemp -d)"; mount "$part" "$tmp"
        btrfs -q subvolume create "$tmp/@"
        umount "$tmp"; rmdir "$tmp"
        echo "  formatted: btrfs $label, subvolume @"
    fi
    uuid="$(blkid -s UUID -o value "$part")"
    fstab_add "$uuid" "$mnt"
done

systemctl daemon-reload
for row in "${DISKS[@]}"; do
    read -r _ label mnt <<< "$row"
    mkdir -p "$mnt"     # not there on a fresh install
    findmnt -rn "$mnt" >/dev/null || mount "$mnt"
    chown "$OWNER:$OWNER" "$mnt"
    systemctl enable --now "$(timer "$mnt")" >/dev/null 2>&1
    echo "  mounted $mnt (owner $OWNER, monthly scrub on)"
done

# /mnt/usb: an empty leftover; removable drives mount under /run/media/$USER
if [[ -d /mnt/usb ]] && ! findmnt -rn /mnt/usb >/dev/null && [[ -z "$(ls -A /mnt/usb)" ]]; then
    rmdir /mnt/usb && echo "removed empty /mnt/usb"
fi
echo "done"; findmnt -t btrfs -o TARGET,SOURCE,OPTIONS | grep -E '/mnt/'
