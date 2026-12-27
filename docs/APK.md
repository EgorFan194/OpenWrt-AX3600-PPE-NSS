# Signed AX3600 APK repository

Versions v1.0.1 and v1.0.2 default to the package repository built for this firmware. It carries the 206 packages in the firmware manifest, including NSS and wireless modules, plus four optional ZRAM packages. Kernel ABI is `6.18.64~3278b4a46e5403da41e6194c372160d7-r1`. [Signed packages.adb](https://egorfan194.github.io/OpenWrt-AX3600-PPE-NSS/apk/v1.0.1/aarch64_cortex-a53/packages.adb).

Use the [Russian guide](APK-RU.md) to verify the index signature and restore the repository list for either release if it has been changed. The CPU1651 test build uses a separate repository. Then run apk update. Additional packages need a build from the pinned source revisions. Use sysupgrade for kernel upgrades.

The release maintainer generates the feed using scripts/export-apk-feed.sh. The signing key stays with the maintainer. The source overlay contains the public verification key and the [pinned repository list](../files/etc/apk/repositories.d/distfeeds.list).

## Optional ZRAM

Run `apk update` followed by `apk add zram-swap` to enable 256 MiB of LZ4 ZRAM swap. Existing installations of the same version from the local bundle do not need to be reinstalled. [Source and package details](https://egorfan194.github.io/OpenWrt-AX3600-PPE-NSS/extras/zram/6.18.64-3278b4a4/README.md).
