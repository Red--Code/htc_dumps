#!/usr/bin/env bash
# Read-only full /system collector for HTC One M9+ (htc_hiau_ml_tuhl).
#
# Captures the complete mounted /system tree (including /system/vendor on this
# non-Treble device) plus non-identifying runtime facts. It never reads /data,
# /cache, /sdcard, persist, NVRAM, modem/radio, SECRO, TEE or calibration.
# It does not write to the phone, change mount state, unlock, or flash anything.

set -Eeuo pipefail
umask 077

OUT_DIR="m9p-system-dump"
if (( $# > 0 )) && [[ -n "$1" ]]; then OUT_DIR="$1"; fi
mkdir -p "$OUT_DIR"

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "Required host command not found: $1"; }

need adb
need tar
need gzip
need sha256sum
need grep
need stat
need wc

adb get-state >/dev/null 2>&1 || die "No ADB device. Boot normal Android and enable USB debugging."
DEVICE="$(adb shell getprop ro.product.device 2>/dev/null | tr -d '\r')"
[[ "$DEVICE" == "htc_hiau_ml_tuhl" ]] || die "Connected device reports ro.product.device='$DEVICE', expected htc_hiau_ml_tuhl."

ROOT_ID="$(adb shell su -c id 2>/dev/null | tr -d '\r' || true)"
grep -q 'uid=0' <<<"$ROOT_ID" || die "Magisk root was not granted. Approve the root prompt on the phone and retry."

# Ensure that tar exists and /system is mounted before streaming anything.
adb shell su -c 'command -v tar >/dev/null 2>&1 && [ -d /system ] && [ -r /system/build.prop ]' >/dev/null 2>&1 \
  || die "The phone does not expose a readable /system tree or tar command."

printf 'Collecting read-only device facts...\n'
{
  echo "HTC One M9+ stock collection"
  echo "Device: $DEVICE"
  echo "Collection time (host): $(date -Is)"
  echo
  echo "=== Selected non-identifying build properties ==="
  for key in \
    ro.product.manufacturer ro.product.brand ro.product.model ro.product.device \
    ro.product.name ro.build.fingerprint ro.build.id ro.build.display.id \
    ro.build.version.release ro.build.version.sdk ro.build.version.incremental \
    ro.build.version.security_patch ro.build.version.codename \
    ro.hardware ro.board.platform ro.mediatek.platform ro.mediatek.version.branch \
    ro.product.cpu.abi ro.product.cpu.abilist ro.zygote ro.treble.enabled \
    ro.sf.lcd_density ro.opengles.version \
    rild.libpath rild.libargs wifi.interface wifi.tethering.interface \
    wifi.direct.interface mediatek.wlan.chip ro.telephony.sim.count; do
      printf '%s=' "$key"
      adb shell getprop "$key" 2>/dev/null | tr -d '\r'
  done
  echo
  echo "=== Kernel ==="
  adb shell su -c 'uname -a; cat /proc/version' 2>&1 | tr -d '\r'
  echo
  echo "=== SELinux ==="
  adb shell su -c 'getenforce' 2>&1 | tr -d '\r'
  echo
  echo "=== Read-only partition capacities (bytes; no contents read) ==="
  adb shell su -c '
    for n in boot recovery system userdata cache; do
      p=/dev/block/bootdevice/by-name/$n
      if [ -e "$p" ]; then
        printf "%s " "$n"
        blockdev --getsize64 "$p" 2>/dev/null || echo unavailable
      fi
    done
  ' 2>&1 | tr -d '\r'
  echo
  echo "=== System/vendor mounts only ==="
  adb shell su -c 'mount' 2>&1 | tr -d '\r' | grep -E ' on /system( |/)| on /vendor ' || true
  echo
  echo "=== Device-tree identity and selected hardware nodes ==="
  adb shell su -c '
    for f in \
      /proc/device-tree/model \
      /proc/device-tree/compatible \
      /proc/device-tree/htc_board_info/htc_pid \
      /proc/device-tree/htc_board_info/htc_project \
      /proc/device-tree/chosen/bootargs; do
      if [ -r "$f" ]; then
        printf "%s: " "$f"
        od -An -tx1 "$f" | tr -d "\n"
        printf "\n"
      fi
    done
    echo "-- candidate panel/touch/fingerprint node paths --"
    find /proc/device-tree -type f 2>/dev/null |
      grep -Ei 'panel|display|touch|fpc|fingerprint|nfc|camera|sensor' |
      head -n 160 || true
  ' 2>&1 | tr -d '\r'
  echo
  echo "=== Kernel module file names (if exposed in /system) ==="
  adb shell su -c '
    for d in /system/lib/modules /system/lib64/modules /system/vendor/lib/modules /system/vendor/lib64/modules; do
      if [ -d "$d" ]; then
        echo "[$d]"
        ls -1 "$d" 2>/dev/null
      fi
    done
  ' 2>&1 | tr -d '\r'
} > "$OUT_DIR/device-baseline.txt"

printf 'Streaming complete /system tree from the phone (read-only)...\n'
# The archive root is "system/". Because /system is a legacy non-Treble
# mount, this includes lib, lib64, hw HALs, modules, bin, xbin, etc, framework,
# app, priv-app and system/vendor. The tar command only reads the mounted tree.
adb exec-out su -c 'tar -cf - -C / system' | gzip -1 > "$OUT_DIR/system_dump.tar.gz"

[[ -s "$OUT_DIR/system_dump.tar.gz" ]] || die "System archive is empty."
gzip -t "$OUT_DIR/system_dump.tar.gz" || die "System archive failed gzip integrity check."
tar -tzf "$OUT_DIR/system_dump.tar.gz" > "$OUT_DIR/system-file-list.txt"

# Fail closed if any path outside the intended /system tree entered the archive.
if grep -Ev '^system(/|$)' "$OUT_DIR/system-file-list.txt" | grep -q .; then
  die "Unexpected path outside system/ found in archive. Do not upload this archive."
fi

# Verify that the important Android 6 system areas are represented.
for path in \
  system/build.prop \
  system/bin \
  system/etc \
  system/framework \
  system/lib \
  system/lib64 \
  system/app \
  system/priv-app; do
  grep -Fxq "$path" "$OUT_DIR/system-file-list.txt" \
    || grep -Fq "$path/" "$OUT_DIR/system-file-list.txt" \
    || printf 'WARNING: expected path not present in archive: %s\n' "$path" >&2
done

{
  echo "=== Archive summary ==="
  printf 'Archive bytes: '
  stat -c '%s' "$OUT_DIR/system_dump.tar.gz"
  printf 'Tar entries: '
  wc -l < "$OUT_DIR/system-file-list.txt"
  echo
  echo "=== SHA-256 ==="
  sha256sum "$OUT_DIR/system_dump.tar.gz"
} > "$OUT_DIR/archive-summary.txt"

(
  cd "$OUT_DIR"
  sha256sum system_dump.tar.gz device-baseline.txt system-file-list.txt archive-summary.txt > SHA256SUMS
)

printf '\nCollection complete:\n'
printf '  %s/system_dump.tar.gz\n' "$OUT_DIR"
printf '  %s/device-baseline.txt\n' "$OUT_DIR"
printf '  %s/system-file-list.txt\n' "$OUT_DIR"
printf '  %s/archive-summary.txt\n' "$OUT_DIR"
printf '  %s/SHA256SUMS\n' "$OUT_DIR"
printf '\nOnly /system and non-identifying runtime metadata were collected.\n'
printf 'No /data, user files, modem/radio, NVRAM, persist, SECRO, TEE or calibration data was read.\n'
printf 'No partition writes, flashes, mount changes or bootloader changes were performed.\n'
