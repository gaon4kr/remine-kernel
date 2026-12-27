# Remine Kernel — Redmi 6 (cereus), Linux 4.19 / Lineage 24

Fork of `7829hw/android_kernel_xiaomi_mt6765` (ACK 4.19.325, `lineage-24.0`),
with Horizon performance tweaks ported (`remine-s` branch).

## Required vendor (do NOT use the 0.6 / 4.9 vendor)
- **4.19 vendor:** `gaon4kr/proprietary_vendor_xiaomi_cereus` (branch `lineage-24.0`),
  forked from `7829hw/proprietary_vendor_xiaomi_cereus`.
- Device tree: `7829hw/android_device_xiaomi_cereus` (`lineage-24.0`); SEPolicy:
  `7829hw/android_device_mediatek_sepolicy_vndr`.
- The 0.6 (4.9) vendor will NOT boot this 4.19 kernel (Mi-logo hang).

## Build (toolchain per build.config.mtk.aarch64: clang-r383902 / clang 11)
```bash
export PATH=/path/to/clang-r383902/bin:$PATH
make O=out ARCH=arm64 LLVM=1 LLVM_IAS=1 mt6765_defconfig
scripts/kconfig/merge_config.sh -m -O out out/.config arch/arm64/configs/xiaomi/cereus.config
make O=out ARCH=arm64 LLVM=1 LLVM_IAS=1 -j"$(nproc)"
```
Output: `out/arch/arm64/boot/Image.gz-dtb` (appended DTB `mediatek/cereus`).

## Install
1. Back up boot: `dd if=/dev/block/mmcblk0p28 of=/sdcard/boot_backup.img`
2. Package `Image.gz-dtb` + `scripts/anykernel.sh` into AnyKernel3 and flash, or fastboot.
3. Use the 4.19 vendor + Lineage 24 (Android 15) stack. Reboot, let it settle.

## Ported tuning
- BBR default TCP congestion (`xiaomi/cereus.config`).
- `scripts/horizon_perf.sh`: schedtune + schedutil up=0/down=20000 + swappiness=100.
- `scripts/horizon_net.sh`: TCP buffers/fastopen/mtu/backlog + BBR select + WiFi ps off.
Install scripts to `/data/adb/service.d/`, `chmod 755`.

## Credits
- gaon4kr (Remine/Horizon tweaks). Base: 7829hw. AnyKernel3: osm0sis.
