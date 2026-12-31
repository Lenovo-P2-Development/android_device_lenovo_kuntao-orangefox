# OrangeFox device tree for Lenovo P2 (`kuntao`)

Unofficial recovery device configuration for the Qualcomm MSM8953 Lenovo P2a42.

| Configuration | Value |
|---|---|
| Recovery branch | `fox_16.0` |
| Architecture | ARM64 / ARM |
| Partition layout | A-only, separate recovery, non-dynamic |
| Kernel | Linux 4.19.325, Kuntao prebuilt |
| Boot image header | v0, 2048-byte pages |
| Recovery partition | 64 MiB |

## Source checkout

Use a Linux host prepared for an Android 16 / OrangeFox build, with Git, Repo, Python 3 (also available as `python`), zip and unzip. The manifest pins the upstream projects used for this device tree rather than duplicating their source.

```bash
mkdir OrangeFox && cd OrangeFox
repo init -u https://github.com/Lenovo-P2-Development/android_device_lenovo_kuntao-orangefox -b fox_16.0 -m manifest/fox_16.0.xml
repo sync -c -j4
```

## Build inputs

The recovery requires the matching Lenovo P2 kernel image (including its DTB) and vendor libraries from an authorized copy of the corresponding Kuntao build. The exact input paths and SHA256 hashes are listed in [prebuilt.sha256](prebuilt.sha256). Proprietary binaries are not redistributed here. The kernel's corresponding source is maintained separately; the exact prebuilt is not included in this repository.

For the matching LOS24 build, use its `obj/KERNEL_OBJ/arch/arm64/boot/Image.gz-kuntao-dtb` and extracted or built `vendor/` directory. From the OrangeFox checkout:

```bash
python3 device/lenovo/kuntao/prepare-prebuilts.py \
  --kernel /path/to/Image.gz-kuntao-dtb \
  --vendor /path/to/vendor
```

The script verifies every input before copying, and will not substitute mismatched binaries. The matching donor build must be available to reproduce this recovery; a different firmware or kernel is not an interchangeable input.

## Build

Apply the device-specific recovery platform patches before building:

```bash
device/lenovo/kuntao/apply-patches.sh
export OUT_DIR=out
export FOX_BUILD_DEVICE=kuntao FOX_BUILD_TYPE=Unofficial
export OF_MAINTAINER=ohh_frman FOX_VANILLA_BUILD=1
export OF_FORCE_PREBUILT_KERNEL=1 FOX_MAINTAINER_PATCH_VERSION=2
export ALLOW_MISSING_DEPENDENCIES=true
unset FOX_VERSION FOX_AB_DEVICE FOX_VIRTUAL_AB_DEVICE FOX_USE_DYNAMIC_PARTITIONS
source build/envsetup.sh
lunch twrp_kuntao-bp2a-eng
export ALLOW_MISSING_DEPENDENCIES=true FOX_MAINTAINER_PATCH_VERSION=2
m -j6 recoveryimage
```

On memory-constrained build hosts, the included Soong patch supports the optional `P2_SOONG_GOMEMLIMIT` setting. The tested host used `11GiB` with 16 GB RAM and swap. This is not a requirement for higher-memory hosts.

Build artifacts are written to `out/target/product/kuntao/`. Use the generated filenames; the packaging label may differ from the internal recovery version in this upstream revision.

## Status

The source is an unofficial development port. ADB, MTP upload/download, boot backup and reboot-to-recovery were tested on the physical Kuntao. Touchscreen initialization, Home button, screen timeout and full recovery reboot were tested on the physical Kuntao. QSEE service registration was observed. FBE decryption of an encrypted data partition is not yet verified.

The current development recovery uses permissive SELinux; it is not a production security boundary. Do not rely on it for protecting data from an untrusted recovery session.

## Credits and licensing

The product configuration is adapted from the TeamWin Kuntao recovery device tree; the recovery platform is based on the OrangeFox project. Original source authorship and per-file license notices are preserved. Device-specific adaptation is maintained by [ohhfrman](https://github.com/ohhfrman).

- [OrangeFox](https://gitlab.com/OrangeFox)
- [TeamWin](https://github.com/TeamWin)
