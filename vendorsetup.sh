# Kuntao-specific OrangeFox configuration.
# SPDX-License-Identifier: GPL-3.0-or-later
if [[ "${FOX_BUILD_DEVICE:-}" == kuntao ]]; then
    export FOX_VANILLA_BUILD=1
    export OF_FORCE_PREBUILT_KERNEL=1
    export FOX_MAINTAINER_PATCH_VERSION=1
    export FOX_BUILD_TYPE=Unofficial
    export OF_MAINTAINER=ohh_frman
    export FOX_DEVICE_MODEL="Lenovo P2"
    export FOX_RECOVERY_VENDOR_PARTITION=/dev/block/bootdevice/by-name/preload
    export FOX_RECOVERY_INSTALL_PARTITION=/dev/block/bootdevice/by-name/recovery
    export FOX_RECOVERY_SYSTEM_PARTITION=/dev/block/bootdevice/by-name/system
    export FOX_RECOVERY_BOOT_PARTITION=/dev/block/bootdevice/by-name/boot
    export TW_DEFAULT_LANGUAGE=en
fi
