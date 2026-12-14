#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config="${1:-$root/configs/x86-64.config}"
config="$(realpath "$config")"
[[ -s "$config" ]] || { echo "Missing configuration." >&2; exit 1; }
grep -Eq '^CONFIG_TARGET_[A-Za-z0-9_]+_DEVICE_[A-Za-z0-9_]+[=]y$' "$config" || { echo "Select an explicit device profile in the configuration." >&2; exit 1; }
[[ $EUID != 0 ]] || { echo "Build as a regular user." >&2; exit 1; }
jobs="${JOBS:-$(nproc)}"
[[ "$jobs" =~ ^[1-9][0-9]*$ ]] || exit 2
ref="${OPENWRT_REF:-openwrt-24.10}"
work="$(mktemp -d "$root/.build.XXXXXXXX")"
echo "Build directory: $work"
git clone --depth 1 --branch "$ref" https://github.com/openwrt/openwrt.git "$work/openwrt"
cd "$work/openwrt"
[[ ! -f "$root/feeds.conf" ]] || cp "$root/feeds.conf" feeds.conf
bash "$root/diy-part1.sh"
./scripts/feeds update -a
./scripts/feeds install -a
bash "$root/diy-part2.sh"
cp "$config" .config
make defconfig
while IFS= read -r symbol; do
  grep -Fxq "$symbol" .config || { echo "Unsupported target: $symbol" >&2; exit 1; }
done < <(grep -E '^CONFIG_TARGET_[A-Za-z0-9_]+_DEVICE_[A-Za-z0-9_]+[=]y$' "$config")
make download -j"$jobs"
make -j"$jobs" || make -j1 V=s
[[ -d bin/targets ]] || exit 1
find bin/targets -type f \( -name '*.img.gz' -o -name '*.bin' -o -name '*.img' -o -name '*.itb' -o -name '*.ubi' -o -name '*.tar' \) -print -quit | grep -q . || { echo "No firmware image found." >&2; exit 1; }
out="$root/output"
[[ ! -e "$out" ]] || { echo "Move the previous output directory first." >&2; exit 1; }
mkdir "$out"
cp -a bin/targets "$out/targets"
cp .config "$out/build.config"
git rev-parse HEAD > "$out/openwrt-commit.txt"
for feed in feeds/*; do
  [[ -d "$feed/.git" ]] || continue
  printf '%s %s\n' "$(basename "$feed")" "$(git -C "$feed" rev-parse HEAD)"
done > "$out/feed-commits.txt"
./scripts/diffconfig.sh > "$out/diffconfig"
( cd "$out"; find targets -type f -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS )
echo "Build artifacts: $out"
