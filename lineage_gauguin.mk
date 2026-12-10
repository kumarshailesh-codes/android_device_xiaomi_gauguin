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

# Inherit some common AxionAOSP/Lineage stuff.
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

# AxionOS device props
AXION_MAINTAINER := Shailesh
AXION_PROCESSOR := Snapdragon_750G
AXION_CAMERA_REAR_INFO := 108,8,2,2
AXION_CAMERA_FRONT_INFO := 16
TARGET_ENABLE_BLUR := true
TARGET_IS_LOW_RAM := false

# AxionOS common flags (device/axion/common/config/flags.mk)
BYPASS_CHARGE_SUPPORTED := true
TARGET_TOUCH_BOOST_SUPPORTED := true
TARGET_DOZE_PICKUP_PULSE_SUPPORTED := true
TARGET_DOZE_SIDE_FPS_PULSE_SUPPORTED := true
TARGET_INCLUDE_AXFX := true

# AudioFX / Dolby
TARGET_INCLUDES_DOLBY := false
TARGET_INCLUDES_DolbyVision := false
TARGET_INCLUDES_OEM_App := false

RELAX_USES_LIBRARY_CHECK := true
MALLOC_SVELTE_FOR_LIBC32 := true
TARGET_BUILD_DEVICE_AS_WEBCAM := true
TARGET_SUPPORTS_QUICK_TAP := true
MAX_EGL_CACHE_KEY_SIZE := 12*1024
MAX_EGL_CACHE_SIZE := 2048*1024

$(call inherit-product, vendor/bcr/bcr.mk)

# Gallery
PRODUCT_PACKAGES += \
    PhotonGallery
