#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

if (( $# != 2 )); then
  printf 'Usage: %s OPENWRT_BUILD_TREE NEW_OUTPUT_DIRECTORY\n' "$0" >&2
  exit 2
fi
project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
build=$(realpath -e -- "$1")
output=$(realpath -m -- "$2")
apk="$build/staging_dir/host/bin/apk"
target="$build/bin/targets/qualcommax/ipq807x"
pkgdir="$build/bin/packages/aarch64_cortex-a53"
manifest="$target/openwrt-qualcommax-ipq807x-xiaomi_ax3600.manifest"
keydir="$project/files/etc/apk/keys"

if ! cmp -s "$build/public-key.pem" "$keydir/ax3600-release.pem"; then
  printf 'The build verification key differs from the release key.\n' >&2
  exit 1
fi

mkdir -- "$output"
python3 - "$manifest" "$target/packages" "$pkgdir" "$output" <<'PY'
from pathlib import Path
import shutil
import sys

manifest, target_packages, package_feeds, output = map(Path, sys.argv[1:])
by_name = {}
for path in (*target_packages.glob('*.apk'), *package_feeds.glob('*/*.apk')):
    if path.name in by_name:
        raise SystemExit(f'Duplicate package filename: {path.name}')
    by_name[path.name] = path

for line in manifest.read_text().splitlines():
    if not line:
        continue
    name, version = line.split(' - ', 1)
    if name == 'base-files' and not version.startswith('1.1~'):
        raise SystemExit('Missing base-files feed fix')
    filename = f'{name}-{version}.apk'
    if filename not in by_name:
        raise SystemExit(f'Package missing from this build: {filename}')
    shutil.copyfile(by_name[filename], output / filename)
PY

cd "$output"
"$apk" --keys-dir "$keydir" verify ./*.apk
"$apk" --keys-dir "$keydir" mkndx \
  --description 'AX3600 PPE + NSS v1.0.1-test (Linux 6.18.64)' \
  --sign-key "$build/private-key.pem" --output packages.adb ./*.apk
"$apk" --keys-dir "$keydir" verify packages.adb
"$apk" adbdump --format json packages.adb | python3 -c '
import json
import sys

expected_abi = "6.18.64~3278b4a46e5403da41e6194c372160d7-r1"
needed = {"kmod-nss-wifi-drv", "kmod-ath11k", "kmod-ath11k-ahb",
          "kmod-ath10k-ct-smallbuffers", "nss-firmware", "nss-firmware-ipq807x"}
packages = json.load(sys.stdin)["packages"]
by_name = {package["name"]: package for package in packages}
if len(by_name) != len(packages) or not needed <= by_name.keys():
    raise SystemExit("Duplicate packages or missing NSS/WLAN packages")
if by_name["kernel"]["version"] != expected_abi:
    raise SystemExit("Unexpected kernel ABI")
for package in packages:
    if package["arch"] not in {"aarch64_cortex-a53", "all", "noarch"}:
        raise SystemExit(f"Unexpected architecture: {package}")
    if package["name"].startswith("kmod-"):
        if f"kernel={expected_abi}" not in package.get("depends", []):
            raise SystemExit("Incorrect dependency for " + package["name"])
print(f"{len(packages)} signed packages, including the complete NSS/WLAN set")
'
cp "$manifest" ax3600-cpu1651.manifest
sha256sum packages.adb ax3600-cpu1651.manifest ./*.apk > SHA256SUMS
sha256sum -c SHA256SUMS --quiet
