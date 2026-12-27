# OpenWrt AX3600 PPE + NSS

[English README](README.md) · [Скачать v1.0.2 (NSS 1497,6 МГц)](https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS/releases/tag/v1.0.2)

OpenWrt с ядром **6.18.64** для Xiaomi AX3600 **R3600 CN** с IPQ8071A. В релизе использована штатная таблица CPU с динамической частотой до **1382,4 МГц**. Ethernet и NAT ускоряются через PPE, Wi-Fi обслуживает NSS 0 на 1497,6 МГц с firmware 12.5-210-HK.R по умолчанию. NSS 1 отключён. В [v1.0.1](https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS/releases/tag/v1.0.1) доступен вариант с таким же CPU и частотой NSS 1689,6 МГц.

[Тестовая сборка CPU1651](https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS/releases/tag/v1.0.1-test) доступна отдельно. На ней владелец подтвердил HE160 и работу аппаратного ускорения по счётчикам, измерил интернет 795/888 Мбит/с и получил до 1,30 Гбит/с в iperf3 на предварительной сборке. Эти результаты относятся к испытаниям CPU1651. Отдельные замеры новой сборки со штатной частотой пока не проведены.

### Установка и сборка

- [Установка и восстановление](docs/INSTALL-RU.md) · [English instructions](docs/INSTALL.md)
- [Сборка из исходников](docs/BUILD-RU.md) · [English instructions](docs/BUILD.md)
- [Подписанный репозиторий APK](docs/APK-RU.md) и [план проверки на роутере](docs/TEST-RU.md)
- [Исходники страницы LuCI Qualcomm NSS](files/www/luci-static/resources/view/status/ax-nss.js) и [сборщика показателей](files/usr/libexec/ax-nss)
- [Ревизии исходников](config/sources.lock) и [конфигурация](config/ax3600.config)

Исходный код OpenWrt и изменения проекта распространяются на условиях GPL-2.0-only там, где это указано. Для двоичных микропрограмм действуют [отдельные лицензии](licenses/FIRMWARE.md). В основе проекта [OpenWrt](https://openwrt.org/), [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss/tree/02e9fb482d9d664c7ac60063ef4f2f9adce8c0a2), [JuliusBairaktaris/nss-packages](https://github.com/JuliusBairaktaris/nss-packages/tree/1f60d7e9409930bbd298eae1831c5b76d21eb1d2) и [пакет микропрограмм NSS от qosmio](https://github.com/qosmio/qca-sdk-nss-fw).
