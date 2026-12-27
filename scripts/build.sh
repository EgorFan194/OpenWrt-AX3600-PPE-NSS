#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
build_tree="$project/work/openwrt-stock"
output="$project/dist"
jobs=${JOBS:-$(nproc)}
prepare_only=false
case "${1:-}" in
  '') ;;
  --prepare-only) prepare_only=true ;;
  *) printf 'Usage: %s [--prepare-only]\n' "$0" >&2; exit 2 ;;
esac
if (( EUID == 0 )); then
  printf 'Run the OpenWrt build as an unprivileged user.\n' >&2
  exit 1
fi

checkout_revision() {
  local destination=$1 remote=$2 revision=$3
  if [[ ! -d "$destination/.git" ]]; then
    git init -q "$destination"
  fi
  if [[ "$(git -C "$destination" rev-parse --verify HEAD 2>/dev/null || true)" != "$revision" ]]; then
    git -C "$destination" fetch --no-tags --depth=1 "$remote" "$revision"
    git -C "$destination" checkout --detach FETCH_HEAD
  fi
  [[ "$(git -C "$destination" rev-parse HEAD)" == "$revision" ]]
}

while read -r name remote revision; do
  [[ -n "$name" ]] || continue
  if [[ "$name" == openwrt ]]; then
    checkout_revision "$build_tree" "$remote" "$revision"
    upstream_revision=$revision
  else
    checkout_revision "$build_tree/feeds/$name" "$remote" "$revision"
  fi
done < "$project/config/sources.lock"

cd "$build_tree"
for patch in "$project"/patches/*.patch; do
  if git apply --check "$patch" 2>/dev/null; then
    git apply "$patch"
  else
    git apply --reverse --check "$patch"
  fi
done

cp -a "$project/files/." files/
awk '$1 != "openwrt" {printf "src-git %s %s^%s\n", $1, $2, $3}' \
  "$project/config/sources.lock" > feeds.conf
./scripts/feeds update -i
./scripts/feeds install -a
cp "$project/config/ax3600.config" .config
make defconfig
cmp .config "$project/config/ax3600.config"
if "$prepare_only"; then
  exit 0
fi

export REVISION="r0-${upstream_revision:0:7}"
export SOURCE_DATE_EPOCH=$(git show -s --format=%ct "$upstream_revision")
make -j"$jobs" download
make -j"$jobs" world

mkdir -p "$output"
target=bin/targets/qualcommax/ipq807x
base=openwrt-qualcommax-ipq807x-xiaomi_ax3600
for suffix in -initramfs-factory.ubi -squashfs-sysupgrade.bin .manifest; do
  cp "$target/$base$suffix" "$output/ax3600-stockcpu$suffix"
done
cp "$project/licenses/"{Qualcomm-NSS.txt,LICENCE.atheros_firmware,LICENSE.QualcommAtheros_ath10k,NOTICE.qca,FIRMWARE.md} "$output/"
(
  cd "$output"
  sha256sum ax3600-stockcpu-initramfs-factory.ubi \
    ax3600-stockcpu-squashfs-sysupgrade.bin ax3600-stockcpu.manifest > SHA256SUMS
  sha256sum -c SHA256SUMS
)
