# Build in Linux or WSL2

Use an unprivileged user and a Linux filesystem, such as the WSL2 home directory. Install the OpenWrt host dependencies. On Ubuntu 24.04:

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

The script fetches the complete OpenWrt and feed source trees at the revisions in [sources.lock](../config/sources.lock) into work/openwrt-nss1497. It applies the APK repository and NSS clock patches, installs the LuCI overlay, verifies the expanded config, downloads package sources using upstream recipes and builds both images. The build downloads proprietary microprograms from their upstream URLs. Their terms are listed in [the firmware notices](../licenses/FIRMWARE.md). Use scripts/build.sh --prepare-only to fetch and configure the source tree without building the images.

Images, package manifest, notices and SHA256SUMS are written to dist. A build on a different host can change binary hashes. Use the published checksums for the release assets. Locally generated keys stay in the local build tree. The [GitHub Actions workflow](../.github/workflows/build.yml) publishes CI artifacts for successful builds.
