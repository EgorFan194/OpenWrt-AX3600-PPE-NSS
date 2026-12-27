# Сборка в Linux или WSL2

Собирайте под обычным пользователем в файловой системе Linux. В WSL2 используйте, например, домашний каталог внутри Ubuntu. Установите зависимости. Пример для Ubuntu 24.04

```sh
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  build-essential clang flex bison g++ gawk gcc-multilib gettext git \
  libelf-dev libncurses-dev libssl-dev python3 python3-setuptools \
  rsync swig time unzip wget zlib1g-dev file zstd
git clone https://github.com/EgorFan194/OpenWrt-AX3600-PPE-NSS.git
cd OpenWrt-AX3600-PPE-NSS
git checkout v1.0.2
JOBS=8 scripts/build.sh
```

Скрипт получает полные деревья OpenWrt и feeds по фиксированным ревизиям из [sources.lock](../config/sources.lock) в work/openwrt-nss1497. Затем применяет патчи репозитория APK и частоты NSS, добавляет страницу LuCI, проверяет итоговую конфигурацию, загружает исходники пакетов из рецептов OpenWrt и собирает оба образа. Двоичные микропрограммы скачиваются у исходных проектов. Условия их распространения перечислены в [уведомлениях](../licenses/FIRMWARE.md). Команда scripts/build.sh --prepare-only только подготавливает исходники и конфигурацию.

Образы, manifest, лицензии и SHA256SUMS сохраняются в dist. Хеши при локальной пересборке могут отличаться. Контрольные суммы GitHub Release относятся к его файлам. Ключи, созданные при сборке, остаются в рабочем дереве. [GitHub Actions](../.github/workflows/build.yml) сохраняет артефакты успешных сборок.
