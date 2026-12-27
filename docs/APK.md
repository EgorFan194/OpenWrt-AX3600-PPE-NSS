# Signed AX3600 APK repository

Version v1.0.1-test defaults to the package repository built for this firmware. It carries the 206 packages in the firmware manifest, including the NSS and wireless modules. Kernel ABI is `6.18.64~3278b4a46e5403da41e6194c372160d7-r1`. [Signed packages.adb](https://egorfan194.github.io/OpenWrt-AX3600-PPE-NSS/apk/v1.0.1-test/aarch64_cortex-a53/packages.adb).

For an existing v1.0.0-test installation with the same ABI and the original verification key, use the commands in [the Russian guide](APK-RU.md) to verify the index signature, back up distfeeds.list and switch to the new repository without reflashing. Then run apk update. Additional packages need a build from the pinned source revisions. Use sysupgrade for kernel upgrades.

The release maintainer generates the feed using scripts/export-apk-feed.sh. The signing key stays with the maintainer. The source overlay contains the public verification key and the [pinned repository list](../files/etc/apk/repositories.d/distfeeds.list).
