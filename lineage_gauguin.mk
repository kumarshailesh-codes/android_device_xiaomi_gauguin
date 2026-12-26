#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
TARGET_SUPPORTS_OMX_SERVICE := false
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from gauguin device
$(call inherit-product, device/xiaomi/gauguin/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Device identifier. This must come after all inclusions.
PRODUCT_NAME := lineage_gauguin
PRODUCT_DEVICE := gauguin
PRODUCT_MODEL := Gauguin
PRODUCT_BRAND := Xiaomi
PRODUCT_MANUFACTURER := Xiaomi
TARGET_VENDOR := Xiaomi
BOARD_VENDOR := Xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="gauguin-user 12 RKQ1.200826.002 V14.0.2.0.SJSMIXM release-keys" \
    BuildFingerprint=Xiaomi/gauguin_global/gauguin:12/RKQ1.200826.002/V14.0.2.0.SJSMIXM:user/release-keys

# Lunaris-AOSP flags
WITH_GMS := true
TARGET_ENABLE_BLUR := true
TARGET_BUILD_DEVICE_AS_WEBCAM := true
BYPASS_CHARGE_SUPPORTED := true
TARGET_SUPPORTS_QUICK_TAP := true
TARGET_OPTIMIZED_DEXOPT := true
SURFACE_FLINGER_BOOST := true
TARGET_SUPPORTED_REFRESH_RATES := 60,90,120

# Dolby
TARGET_INCLUDES_DOLBY := true
TARGET_INCLUDES_DolbyVision := true
TARGET_INCLUDES_OEM_App := true

# Misc
RELAX_USES_LIBRARY_CHECK := true
MALLOC_SVELTE_FOR_LIBC32 := true
MAX_EGL_CACHE_KEY_SIZE := 12*1024
MAX_EGL_CACHE_SIZE := 2048*1024

$(call inherit-product, vendor/bcr/bcr.mk)

# Gallery
PRODUCT_PACKAGES += \
    PhotonGallery
