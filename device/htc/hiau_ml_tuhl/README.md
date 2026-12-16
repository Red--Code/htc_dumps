# HTC One M9+ (M9pw) — LineageOS 16 device-tree scaffold

Target: HTC One M9+ Europe, product codename `htc_hiau_ml_tuhl`, MT6795,
firmware 2.30.401.1 / Android 6.0 (API 23).

## Current state

This directory is an **initial, evidence-backed product/build scaffold**. It is
not yet a complete device tree and does not produce a bootable or flashable ROM.

Files currently establish:
- the ARM64 + ARM32 userspace ABI arrangement;
- the MT6795 board platform;
- the boot-image base, offsets, page size and command line recovered from the
  supplied boot backup;
- measured 32 MiB boot/recovery and 4.61 GiB system capacities;
- the stock single-SIM RIL property names and WQHD display identity; and
- legacy non-Treble placement of vendor files under `/system/vendor`.

## Deliberately unresolved

1. **Kernel:** the handset's boot image says
   `3.10.72-00985-g797d1b3`. The available exact-device source repository
   `tbalden/android_kernel_htc_m9pw` builds 3.10.61. Do not use that output as
   a drop-in replacement. No verified matching 3.10.72 M9+ source has been
   identified.
2. **Vendor dump:** the GitHub repository currently contains only a partial
   `system_dump` tree. The complete `/system/lib`, `/system/lib64`,
   `/system/vendor`, `/system/etc`, `/system/bin` and application/framework
   inventory is not in the branch used for this scaffold.
3. **Ramdisk:** exact stock fstab and HTC init import order must be integrated
   from a clean stock ramdisk. The previously supplied boot backup is Magisk
   patched.
4. **DTB selection:** the M9+ kernel image contains three HTC DTBs whose
   `htc_pid` values are 0, 1 and 2. Keep all variants until the active PID and
   panel are read from this handset.
5. **HAL/service compatibility:** RIL, PowerVR G6200/gralloc/HWC, camera,
   audio, MT6630 Wi-Fi/Bluetooth, GPS, fingerprint, NFC, Trustonic, init and
   SELinux policy must be migrated and tested individually.

## References

- HTC M9+ kernel source baseline (3.10.61):
  https://github.com/tbalden/android_kernel_htc_m9pw/tree/1.88
- HTC M9+ historical recovery tree:
  https://github.com/sabpprook/android_device_htc_hiau_ml_tuhl/tree/android-5.1
- MT6795 Android 9 reference:
  https://github.com/Le1s/android_device_leeco_x3/tree/lineage-16.0-pie
- MT6795 Android 9 kernel reference:
  https://github.com/Le1s/android_kernel_leeco_x3/tree/android-9.x_entangled

The LeEco X500 source is reference material only; its partition sizes, kernel,
display, touch, camera, modem and board-specific settings are not HTC M9+ data.

## Safety

Do not flash this scaffold. Do not alter preloader, modem/radio, NVRAM, SECRO,
TEE, persist, calibration or factory partitions. Establish a verified recovery
path first, especially because S-ON and unlock state have not been conclusively
reconciled.
