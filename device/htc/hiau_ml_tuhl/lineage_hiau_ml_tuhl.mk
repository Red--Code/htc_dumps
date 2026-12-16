# HTC One M9+ (M9pw) — product definition scaffold.
# This product is intentionally not declared build-ready until the matching
# kernel source/prebuilt and full stock vendor extraction are integrated.

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base_telephony.mk)
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

$(call inherit-product, device/htc/hiau_ml_tuhl/device.mk)

PRODUCT_NAME := lineage_hiau_ml_tuhl
PRODUCT_DEVICE := hiau_ml_tuhl
PRODUCT_BRAND := HTC
PRODUCT_MODEL := HTC One M9+
PRODUCT_MANUFACTURER := HTC

PRODUCT_GMS_CLIENTID_BASE := android-htc

# Preserve the shipping API generation: the stock device shipped on Android 6.0.
PRODUCT_SHIPPING_API_LEVEL := 23

# Actual handset is WQHD (1440x2560), 5.2-inch, density 640.
TARGET_SCREEN_WIDTH := 1440
TARGET_SCREEN_HEIGHT := 2560

# Retain the HTC product identity reported by the stock build.
PRODUCT_BUILD_PROP_OVERRIDES += \
    TARGET_DEVICE=htc_hiau_ml_tuhl \
    PRODUCT_NAME=hiau_ml_tuhl_htc_europe \
    PRIVATE_BUILD_DESC="2.30.401.1 CL821792 release-keys"
