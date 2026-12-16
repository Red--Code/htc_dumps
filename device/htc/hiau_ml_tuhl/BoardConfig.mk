# HTC One M9+ / M9pw — evidence-backed LineageOS 16 BoardConfig scaffold.
#
# This is a starting point only. Do not build/flash a boot image from this file
# until the exact HTC 3.10.72 kernel lineage (or a validated stock-kernel
# prebuilt workflow) and full init/fstab/vendor inputs have been resolved.

DEVICE_PATH := device/htc/hiau_ml_tuhl

# SoC / architecture, confirmed by the stock build and M9+ device tree.
TARGET_BOOTLOADER_BOARD_NAME := mt6795
TARGET_BOARD_PLATFORM := mt6795
TARGET_NO_BOOTLOADER := true

TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := cortex-a53
TARGET_CPU_SMP := true

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a53

# MT6795 / legacy MTK hardware stack.
BOARD_USES_MTK_HARDWARE := true
BOARD_HAS_MTK_HARDWARE := true
MTK_HARDWARE := true
TARGET_USES_64_BIT_BINDER := true

# Stock boot image header, offsets and command line parsed from boot.emmc.win.
BOARD_KERNEL_BASE := 0x40078000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_MKBOOTIMG_ARGS := \
    --kernel_offset 0x00008000 \
    --ramdisk_offset 0x03f88000 \
    --second_offset 0x00e88000 \
    --tags_offset 0x0df88000
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
BOARD_KERNEL_IMAGE_NAME := Image.gz-dtb

# Live partition capacities measured on this specific Europe handset.
# Do not replace these with 16 MiB / 2.3 GiB values from historical TWRP trees.
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 4949278720
BOARD_USERDATAIMAGE_PARTITION_SIZE := 25107103744

TARGET_USERIMAGES_USE_EXT4 := true
BOARD_HAS_LARGE_FILESYSTEM := true

# The handset shipped with Android 6.0 (API 23), is non-Treble, and relies on
# legacy in-system vendor libraries. HIDL/service compatibility still needs
# explicit integration from the full vendor and init inventories.
PRODUCT_SHIPPING_API_LEVEL := 23

# Camera and audio settings below are platform-reference flags only. Re-check
# all of them against the HTC HALs before enabling them in a real build.
TARGET_HAS_LEGACY_CAMERA_HAL1 := true
TARGET_USES_NON_TREBLE_CAMERA := true
BOARD_USES_MTK_AUDIO := true
LEGACY_MTK_AV_BLOB := true
USE_XML_AUDIO_POLICY_CONF := 1

# Intentionally not set here:
# TARGET_KERNEL_SOURCE / TARGET_KERNEL_CONFIG / TARGET_PREBUILT_KERNEL
#   The available HTC M9pw source is 3.10.61; this handset runs 3.10.72.
# BOARD_FLASH_BLOCK_SIZE
# DEVICE_MANIFEST_FILE / DEVICE_MATRIX_FILE
# TARGET_RECOVERY_FSTAB / fstab and init imports
# Wi-Fi/RIL/fingerprint/NFC service wiring and SELinux policy
