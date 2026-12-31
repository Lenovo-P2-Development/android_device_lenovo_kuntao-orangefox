# Adapted from the TeamWin Kuntao recovery product.
# SPDX-License-Identifier: Apache-2.0
PRODUCT_RELEASE_NAME := kuntao
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_DEVICE := kuntao
PRODUCT_NAME := twrp_kuntao
PRODUCT_BRAND := Lenovo
PRODUCT_MODEL := Lenovo P2a42
PRODUCT_MANUFACTURER := LENOVO
PRODUCT_SHIPPING_API_LEVEL := 23

PRODUCT_USE_DYNAMIC_PARTITIONS := false
AB_OTA_UPDATER := false
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false
PRODUCT_SYSTEM_PROPERTIES += ro.recovery.usb.vid=18D1 ro.recovery.usb.adb.pid=D001 ro.recovery.usb.fastboot.pid=4EE0
