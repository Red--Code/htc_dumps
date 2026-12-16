# HTC One M9+ Android 9 port audit update — 2026-12-16

Target: HTC One M9+ Europe, `htc_hiau_ml_tuhl` / M9pw, MT6795, stock Android 6.0 API 23.
Goal: LineageOS 16.0 / Android 9.

## Repository state

- The `main` branch is still at `91d82306820176f8d5af6df713e0a55044788304` (19 November 2026). Its `system_dump` contains build.prop and a small framework subset only; the complete `/system/lib`, `lib64`, `vendor`, `etc`, `bin`, and app inventory is not present.
- `android9-port-work` has an initial LineageOS product/device scaffold and a read-only ADB collector for the complete mounted `/system` tree. Scaffold validation passed in Actions run [49839608273](https://github.com/Red--Code/htc_dumps/actions/runs/49839608273).
- `android9-source-assessment` has a read-only HTC One X9 kernel/DTB audit. Actions run [49839177333](https://github.com/Red--Code/htc_dumps/actions/runs/49839177333) succeeded; its text artifact is [htc-m9p-x9-kernel-and-dtb-audit](https://github.com/Red--Code/htc_dumps/actions/runs/49839177333).

## New HTC One X9 kernel-lineage reference

The public HTC One X9 Android 6.0 tree contains a prebuilt kernel, not source. Its decompressed image reports:

- Linux `3.10.72-gcdacfd9`
- GCC 4.9.x-google
- Build date 19 February 2016
- Build path `E56MLDTUL_Asia_TW_M60_CRC_Sense70GP_Stable_471546`

The M9+ stock image reports Linux `3.10.72-00985-g797d1b3`, built 18 October 2016 from `HIAUMLTUHL_HTC_WWE_M60_CRC_Sense70_Stable_MR_487629`.

This is a useful HTC/MT6795 same-minor-version comparison. It is not the same kernel revision and is not a flash candidate. The X9 DTB uses a different touchscreen (Himax 852xes) and NFC hardware; the M9+ DTBs identify MAX1187X, PN544, FPC fingerprint, AK8789 hall sensor, and JDI/Tianma panel alternatives. Keep the M9+ multi-DTB data and board drivers.

The exact M9+ kernel source currently found remains Linux 3.10.61. HTCDev's M9+ Europe source listing is for Android 5.0.2 / firmware 1.85.401.5, not the user's Android 6.0 / 3.10.72 build. No verified exact 3.10.72 M9+ source has been located.

## Recounted vendor inventory

The supplied archives contain 267 unique regular ELF files:

- 137 ELF32 (ARM)
- 130 ELF64 (AArch64)
- 2,365 `DT_NEEDED` edges
- 1,842 archive-only unresolved edges
- 85 unresolved ABI/SONAME pairs across 46 unique SONAMEs

The hardware archive also has six symlink aliases (four Gatekeeper aliases and two PowerVR OpenCL aliases); these are not additional ELF objects. An unresolved dependency within the captured archives does not prove it is absent from the phone: most unresolved names are normal Android platform/framework libraries.

Nine likely MTK camera/video SONAMEs remain unseen in the captured archives:

- `lib3aIP.so`
- `libcam3_utils.so`
- `libmp4enc_sa.ca7.so`
- `libmtkjpeg.so`
- `libvc1dec_sa.ca7.so`
- `libvcodec_oal.so`
- `libvcodec_utility.so`
- `libvp8dec_sa.ca7.so`
- `libvp8enc_sa.ca7.so`

The hardware blobs include dual-ABI audio, camera, fingerprint, GPS, gralloc/HWC, keystore, lights and sensors HALs; PowerVR G6200 userspace; MT6630 Wi-Fi/Bluetooth firmware; and touchscreen firmware. The M9+ device tree says PN544, while the captured archive has a `nfc_nci_pn547.default.so` filename. Confirm the expected NFC HAL/service on the actual stock system before using it.

## Current build status

The `android9-port-work` device tree remains a scaffold, not a full device tree. It has evidence-backed platform/ABI/boot-header/partition settings and a product definition, but still lacks:

- verified M9+ 3.10.72 kernel source/build path;
- complete init/fstab import chain from a clean stock ramdisk;
- complete vendor extraction and proprietary makefile;
- HAL/service integration, HIDL compatibility manifest, and SELinux policy;
- verified active `htc_pid` and display panel selection.

No LineageOS 16 ROM or flashable installer has been built.

## Next gates

1. Run `scripts/collect-stock-system.sh` on the rooted M9+ while normal Android is running. It reads only `/system` and non-identifying runtime facts; it does not read `/data`, user files, NVRAM, modem/radio, persist, SECRO, TEE or calibration.
2. Upload its `system_dump.tar.gz` as a GitHub Release asset or using Git LFS. Do not add personal data or unrelated partitions.
3. Resolve the nine MTK libraries, stock init services, audio/media configuration, firmware paths and all 32/64-bit dependencies from the full dump.
4. Capture the live `htc_pid` and active display panel.
5. Continue searching for the exact HTC 3.10.72 source or define a demonstrably compatible stock-kernel build strategy. Do not substitute the X9, LeEco, Allview, or historical 3.10.61 kernel.
6. Only then build and inspect a non-flashing test image.

## Safety

Do not write preloader, modem/radio, NVRAM, SECRO, TEE, persist, calibration or factory partitions. Do not flash any generic MT6795 or HTC X9 kernel as an M9+ image.
