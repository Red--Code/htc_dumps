# HTC One M9+ product makefile scaffold.
LOCAL_PATH := device/htc/hiau_ml_tuhl

# This handset is legacy non-Treble. Place vendor compatibility files under
# /system/vendor rather than inventing a separate vendor partition.
TARGET_COPY_OUT_VENDOR := system/vendor

# Generated after the complete stock /system and hardware blob inventory is
# available. Until then this include is intentionally optional.
$(call inherit-product-if-exists, vendor/htc/hiau_ml_tuhl/hiau_ml_tuhl-vendor.mk)

PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=640 \
    ro.board.platform=mt6795 \
    ro.mediatek.platform=MT6795 \
    ro.telephony.sim.count=1 \
    rild.libpath=mtk-ril.so \
    rild.libargs=-d /dev/ttyC0 \
    wifi.interface=wlan0 \
    wifi.tethering.interface=ap0 \
    wifi.direct.interface=p2p0

# No vendor services, proprietary copy rules, init scripts or HAL manifests
# are added until their exact files and dependencies are present in the dump.
