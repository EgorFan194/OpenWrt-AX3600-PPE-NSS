# Firmware notices

These notices accompany the AX3600 binary images. The GPL notice for this repository's source changes does not apply to third-party binary firmware.

| Component | Origin and terms |
|---|---|
| Qualcomm NSS 12.5 and 11.4 | Unmodified binaries from the [NSS firmware release](https://github.com/qosmio/qca-sdk-nss-fw/releases/tag/v2025.05.01). Redistribution is covered by [Qualcomm-NSS.txt](Qualcomm-NSS.txt) and use is limited to the chipset under those terms. |
| Qualcomm IPQ8074 ath11k firmware and QCA9887 board data from linux-firmware | [linux-firmware](https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/) with [LICENCE.atheros_firmware](LICENCE.atheros_firmware), [LICENSE.QualcommAtheros_ath10k](LICENSE.QualcommAtheros_ath10k) and [NOTICE.qca](NOTICE.qca). |
| QCA9887 CT community firmware | Unmodified community binary downloaded by the OpenWrt recipe. Candela permits the uses of official Qualcomm Atheros firmware for the community variant. The Qualcomm Atheros notice is provided with this distribution. [Candela 10.1 firmware terms](https://www.candelatech.com/ath10k-10.1.php). |
| AX3600 board definitions | OpenWrt's [public qca-wireless board-data project](https://git.openwrt.org/project/firmware/qca-wireless.git), version and hash set by the OpenWrt ipq-wifi recipe. Individual radio calibration is loaded locally from the router's ART partition. |

The upstream OpenWrt and feed package recipes identify other software, licenses and source archives included by the package configuration. Repositories and package versions are identified in the project source lock and the release manifest. Firmware binaries are packaged in the install images only.
