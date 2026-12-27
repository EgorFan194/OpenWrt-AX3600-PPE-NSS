# OpenWrt AX3600 PPE + NSS

[Русский README](README-RU.md) · [Download v1.0.1-test](https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS/releases/tag/v1.0.1-test)

OpenWrt with Linux **6.18.64** for the Xiaomi AX3600 **R3600 CN** and its IPQ8071A. The test image raises the maximum CPU frequency to **1651.2 MHz** and retains dynamic CPU frequency scaling. Wired routing and NAT use the Qualcomm PPE. The integrated ath11k radios use NSS Wi-Fi offload with firmware 12.5-210-HK.R by default. NSS runs at 1689.6 MHz, with the original Linux temperature limits.

### Hardware results reported by the owner

| Check | Result |
|---|---|
| CPU and NSS clocks | CPU up to 1651.2 MHz, NSS 1689.6 MHz |
| Wi-Fi | HE160, NSS Firmware 12.5 |
| Offload | PPE and NSS Wi-Fi confirmed using hardware counters |
| Local throughput | iperf3 up to 1.30 Gbit/s on a preliminary build |
| Internet speed | 795 Mbit/s down, 888 Mbit/s up |

Long-term CPU overclock stability is still under test. Throughput varies with the client, link and traffic. The release includes the same CPU and NSS configuration with the build-label row removed from the monitor.

### Install and build

- [Installation and recovery](docs/INSTALL.md) · [Russian instructions](docs/INSTALL-RU.md)
- [Build from source](docs/BUILD.md) · [Russian instructions](docs/BUILD-RU.md)
- [Hardware test plan](docs/TEST-RU.md)
- [Signed APK repository](docs/APK.md)
- [LuCI Qualcomm NSS source](files/www/luci-static/resources/view/status/ax-nss.js) and [diagnostic collector](files/usr/libexec/ax-nss)
- [Source revisions](config/sources.lock), [build configuration](config/ax3600.config) and [CPU patch](patches/0001-ax3600-cpu-1651.patch)

OpenWrt and project changes are covered by GPL-2.0-only where specified. The [firmware notices](licenses/FIRMWARE.md) describe the separate terms for binary firmware. The project is based on [OpenWrt](https://openwrt.org/), [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss/tree/02e9fb482d9d664c7ac60063ef4f2f9adce8c0a2), [JuliusBairaktaris/nss-packages](https://github.com/JuliusBairaktaris/nss-packages/tree/1f60d7e9409930bbd298eae1831c5b76d21eb1d2) and the [NSS firmware packaging by qosmio](https://github.com/qosmio/qca-sdk-nss-fw).
