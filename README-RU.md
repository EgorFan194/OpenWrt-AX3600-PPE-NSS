# OpenWrt AX3600 PPE + NSS

[English README](README.md) · [Скачать v1.0.1-test](https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS/releases/tag/v1.0.1-test)

OpenWrt с ядром **6.18.64** для Xiaomi AX3600 **R3600 CN** с IPQ8071A. Тестовый образ поднимает верхнюю ступень CPU до **1651,2 МГц**. CPU меняет частоту динамически. Маршрутизация и NAT ускоряются через PPE, встроенные радиомодули ath11k используют NSS Wi-Fi. По умолчанию загружается NSS Firmware 12.5-210-HK.R. Частота NSS составляет 1689,6 МГц. Температурные пороги исходной сборки сохранены.

### Результаты испытаний владельца AX3600

| Проверка | Результат |
|---|---|
| Частоты | CPU до 1651,2 МГц, NSS 1689,6 МГц |
| Wi-Fi | HE160, NSS Firmware 12.5 |
| Ускорение | Работа PPE и NSS Wi-Fi подтверждена аппаратными счётчиками |
| Локальная скорость | iperf3 до 1,30 Гбит/с на предварительной сборке |
| Скорость интернета | 795 Мбит/с на приём, 888 Мбит/с на передачу |

Длительная стабильность разгона ещё проверяется. Скорость зависит от клиента, канала и трафика. В релизе сохранены настройки CPU и NSS, использованные для теста, и удалена строка «Сборка» из мониторинга.

### Установка и сборка

- [Установка и восстановление](docs/INSTALL-RU.md) · [English instructions](docs/INSTALL.md)
- [Сборка из исходников](docs/BUILD-RU.md) · [English instructions](docs/BUILD.md)
- [План проверки на роутере](docs/TEST-RU.md)
- [Подписанный репозиторий APK](docs/APK-RU.md)
- [Исходники страницы LuCI Qualcomm NSS](files/www/luci-static/resources/view/status/ax-nss.js) и [сборщика показателей](files/usr/libexec/ax-nss)
- [Ревизии исходников](config/sources.lock), [конфигурация](config/ax3600.config) и [патч частоты CPU](patches/0001-ax3600-cpu-1651.patch)

Исходный код OpenWrt и изменения проекта распространяются на условиях GPL-2.0-only там, где это указано. Для двоичных микропрограмм действуют [отдельные лицензии](licenses/FIRMWARE.md). В основе проекта [OpenWrt](https://openwrt.org/), [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss/tree/02e9fb482d9d664c7ac60063ef4f2f9adce8c0a2), [JuliusBairaktaris/nss-packages](https://github.com/JuliusBairaktaris/nss-packages/tree/1f60d7e9409930bbd298eae1831c5b76d21eb1d2) и [пакет микропрограмм NSS от qosmio](https://github.com/qosmio/qca-sdk-nss-fw).
