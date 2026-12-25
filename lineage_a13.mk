#
# SPDX-FileCopyrightText: 2026 Langsdorff
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/samsung/a13

# Inherit from the common tree
$(call inherit-product, device/samsung/s5e3830-common/common.mk)
$(call inherit-product, device/samsung/s5e3830-common/products/legacy_boot.mk)
$(call inherit-product, device/samsung/s5e3830-common/products/radio_hal.mk)

PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH)

# Audio
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml

# NFC
PRODUCT_PACKAGES += \
    android.hardware.nfc-service.nxp \
    libpn557_fw

PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH)/nfc/nxp

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/nfc/com.nxp.mifare.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/com.nxp.mifare.xml \
    $(DEVICE_PATH)/nfc/nxp/nfc-service-nxp_a13.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/nfc-service-nxp_a13.rc \
    vendor/samsung/a13/proprietary/vendor/etc/nfc/libnfc-nxp_RF.conf:$(TARGET_COPY_OUT_VENDOR)/libnfc-nxp_RF.conf

# Overlays
PRODUCT_PACKAGES += \
    FrameworkResOverlayA13

# Touch, grip and sensorhub firmware, requested before /vendor is mounted
PRODUCT_COPY_FILES += \
    $(foreach f,abov/a96t396_a13_main.bin sensorhub/shub_nacho_a13.bin tsp_himax/hx83112f_a13.bin tsp_novatek/nt36672_a13_csot.bin tsp_novatek/nt36672_a13_csot_mp.bin tsp_novatek/nt36672_a13_tianma.bin tsp_novatek/nt36672_a13_tianma_mp.bin tsp_ovt/td4375_a13_boe.bin,\
        vendor/samsung/a13/proprietary/vendor/firmware/$(f):$(TARGET_COPY_OUT_RAMDISK)/lib/firmware/$(f) \
        vendor/samsung/a13/proprietary/vendor/firmware/$(f):$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/$(f))

# Call the proprietary setup
$(call inherit-product, vendor/samsung/a13/a13-vendor.mk)

# Device identifier
PRODUCT_NAME := lineage_a13
PRODUCT_DEVICE := a13
PRODUCT_SYSTEM_DEVICE := a13

# Real A13 model name. Fingerprint as supplied, not verified against stock
PRODUCT_MODEL := SM-A135F
PRODUCT_SYSTEM_NAME := a13nsxx
PRODUCT_SYSTEM_MODEL := SM-A135F

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="a13nsxx-user 17 CP4A.261205.010 A135FXXSEEZB2 release-keys" \
    BuildFingerprint=samsung/a13nsxx/a13:17/CP4A.261205.010/A135FXXSEEZB2:user/release-keys \
    DeviceProduct=a13nsxx \
    SystemName=a13nsxx

# backuptool, the OTA updater-script extracts the install/ folder
PRODUCT_COPY_FILES += \
    vendor/lineage/prebuilt/common/bin/backuptool.sh:install/bin/backuptool.sh \
    vendor/lineage/prebuilt/common/bin/backuptool.functions:install/bin/backuptool.functions
