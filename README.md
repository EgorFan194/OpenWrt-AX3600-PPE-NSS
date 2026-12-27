# OpenWrt AX3600 PPE + NSS

[Русский README](README-RU.md) · [Download v1.0.2 (1497.6 MHz NSS)](https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS/releases/tag/v1.0.2)

OpenWrt with Linux **6.18.64** for the Xiaomi AX3600 **R3600 CN** and its IPQ8071A. The release uses the original CPU operating points, with dynamic scaling up to **1382.4 MHz**. Qualcomm PPE accelerates Ethernet and NAT. NSS 0 handles Wi-Fi offload with firmware 12.5-210-HK.R by default at 1497.6 MHz. NSS 1 stays disabled. [v1.0.1](https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS/releases/tag/v1.0.1) keeps the same CPU frequency and sets NSS to 1689.6 MHz.

The [CPU1651 test build](https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS/releases/tag/v1.0.1-test) remains available separately. Its owner reported HE160, working hardware offload counters, 795/888 Mbit/s Internet speed and up to 1.30 Gbit/s iperf3 on a preliminary build. Those figures apply to the CPU1651 testing and have not been independently measured on the stock-frequency release.

### Install and build

- [Installation and recovery](docs/INSTALL.md) · [Russian instructions](docs/INSTALL-RU.md)
- [Build from source](docs/BUILD.md) · [Russian instructions](docs/BUILD-RU.md)
- [Signed APK repository](docs/APK.md) and [hardware test plan](docs/TEST-RU.md)
- [LuCI Qualcomm NSS source](files/www/luci-static/resources/view/status/ax-nss.js) and [diagnostic collector](files/usr/libexec/ax-nss)
- [Source revisions](config/sources.lock) and [build configuration](config/ax3600.config)

OpenWrt and project changes are covered by GPL-2.0-only where specified. The [firmware notices](licenses/FIRMWARE.md) describe the separate terms for binary firmware. The project is based on [OpenWrt](https://openwrt.org/), [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss/tree/02e9fb482d9d664c7ac60063ef4f2f9adce8c0a2), [JuliusBairaktaris/nss-packages](https://github.com/JuliusBairaktaris/nss-packages/tree/1f60d7e9409930bbd298eae1831c5b76d21eb1d2) and the [NSS firmware packaging by qosmio](https://github.com/qosmio/qca-sdk-nss-fw).
