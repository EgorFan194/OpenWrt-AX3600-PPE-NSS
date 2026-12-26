# Installation and recovery

For Xiaomi AX3600 R3600 CN with the original bootloader and 256 MiB NAND. Check the exact partition map and the active slot before writing any image. The test image raises CPU frequency to 1651.2 MHz. Long-term stability is still under test. Have an Ethernet connection, stable power, a compatible official R3600 CN recovery image and the Xiaomi repair tool ready.

## Verify the files and partition map

Download both images, the manifest and SHA256SUMS from the same GitHub release, then run sha256sum -c SHA256SUMS on your computer. Archive your own router's partitions and boot environment locally before the first flash. The [Russian guide](INSTALL-RU.md) gives the partition offsets and the read-only backup procedure.

For the first stage, use an already authorized administrative SSH session on stock firmware. Inspect cat /proc/mtd, cat /proc/cmdline, ubinfo -a and nvram get flag_boot_rootfs. Match the active slot across these readings. The inactive stock slot is rootfs_1 when the active flag is 0, and rootfs when it is 1. Confirm the corresponding MTD index by name and check that the target is unmounted and can fit the image with room for bad blocks.

1. Copy initramfs-factory.ubi to /tmp/ax.ubi on the stock router and verify its SHA-256. Follow the [guarded stock installation commands](INSTALL-RU.md#переход) and substitute the MTD index you verified. Write only to the inactive stock rootfs slot using ubiformat and the R3600 geometry of 2048-byte NAND pages and a 2048-byte VID offset. Set both boot slot flags to the written slot after ubiformat succeeds. Verify the flags before rebooting.
2. Connect by Ethernet to 192.168.1.1 after it boots. Check ubus call system board for xiaomi,ax3600, review the partition map and set a password. Upload the matching squashfs-sysupgrade.bin as /tmp/ax.bin. Verify its SHA-256 and run sysupgrade -T /tmp/ax.bin. The first permanent installation formats both OpenWrt UBI areas and removes the remaining stock slot and old data.
3. After the test succeeds, run sysupgrade -n /tmp/ax.bin. Leave power connected until the router has restarted. Configure the country and secure Wi-Fi from LAN. Existing OpenWrt installations with the matching board and NAND layout can start at the sysupgrade stage. Stop if sysupgrade rejects the image.

The migration updates U-Boot environment flags. The U-Boot code and factory radio calibration partitions remain outside the firmware write targets.

## Recovery

If Ethernet is still accessible, collect logs and use OpenWrt failsafe or reinstall a compatible sysupgrade image after checking its model and hash. See [the full recovery guide](INSTALL-RU.md#восстановление).

If OpenWrt cannot boot, connect the PC directly by Ethernet and use Xiaomi's recovery utility with a signed R3600 CN stock image. Follow the utility's recovery instructions and hold Reset while powering on to enter recovery. If the router cannot start recovery or rejects the image, preserve the current NAND contents and collect a UART boot log using the correct signal level. Never flash another router's full NAND dump or erase ART or U-Boot to recover the firmware.

The installation procedure is based on [OpenWrt's AX3600 support commit](https://github.com/openwrt/openwrt/commit/8364f0816417bfe404f7bded4eaa4f4a60c6d006).
