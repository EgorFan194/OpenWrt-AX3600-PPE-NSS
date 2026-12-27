# Репозиторий APK для AX3600

Прошивки v1.0.1 и v1.0.2 используют подписанный репозиторий своей сборки. Его 206 пакетов соответствуют manifest, включая модули NSS и Wi-Fi. Точная зависимость kmod от ядра — `6.18.64~3278b4a46e5403da41e6194c372160d7-r1`. NSS Wi-Fi и PPE сохранены. [Подписанный индекс packages.adb](https://egorfan194.github.io/OpenWrt-AX3600-PPE-NSS/apk/v1.0.1/aarch64_cortex-a53/packages.adb).

На v1.0.1 и v1.0.2 проверьте пакеты и ключ по SSH. Для CPU1651 используйте отдельный репозиторий из инструкции к v1.0.1-test:

```sh
apk list --installed kernel kmod-nss-wifi-drv nss-firmware-ipq807x
sha256sum /etc/apk/keys/public-key.pem
```

Ожидаемый SHA-256 ключа проверки — `3d5fa34aa619518920102d2ae27c4f8d7b8ecc57ad63c2ab6a70a14ddd2ba729`. Если на v1.0.1 или v1.0.2 список был изменён, его можно восстановить без перепрошивки. Сначала скачайте индекс и проверьте подпись уже установленным ключом.

```sh
url='https://egorfan194.github.io/OpenWrt-AX3600-PPE-NSS/apk/v1.0.1/aarch64_cortex-a53/packages.adb'
f=/etc/apk/repositories.d/distfeeds.list
if curl -fsSL "$url" -o /tmp/ax3600-packages.adb && apk verify /tmp/ax3600-packages.adb; then
  [ -e "$f.before-ax3600" ] || cp -p "$f" "$f.before-ax3600"
  printf '%s\n' "$url" > "$f.new" && mv "$f.new" "$f" && apk update
fi
```

При другом ABI или ключе используйте предназначенную для этого устройства сборку. Подключение rolling snapshots может добавить пакеты с несовместимым ABI. Если APK сообщает об ошибке другого URL, проверьте активные записи в customfeeds.list. Этот репозиторий покрывает пакеты релиза. Для дополнительных пакетов соберите их по зафиксированным ревизиям. Для обновления ядра используйте sysupgrade.

## Проверка и пересборка

Сравните диагностический вывод /usr/libexec/ax-nss до и после apk update. Проверьте NSS boot и рост счётчиков vdev во время передачи по Wi-Fi. Само обновление индекса не переустанавливает пакеты и не перезапускает драйверы.

Репозиторий строится из APK официальной сборки проекта скриптом scripts/export-apk-feed.sh, которому передаются путь к собранному дереву OpenWrt и новый каталог экспорта. Скрипт проверяет подписи всех APK, ABI и наличие модулей NSS. Подпись индекса использует закрытый ключ сборки, который остаётся у сопровождающего. Самостоятельная CI-сборка создаёт собственный ключ для своих APK, а ключ проверки официального feed встроен в оверлей. [Исходный distfeeds.list](../files/etc/apk/repositories.d/distfeeds.list).
