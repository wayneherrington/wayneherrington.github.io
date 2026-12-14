#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for file in build.sh diy-part1.sh diy-part2.sh test.sh; do bash -n "$root/$file"; done
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
printf 'src-git packages https://example.invalid/packages\n' > feeds.conf.default
cp feeds.conf.default original
ENABLE_HELLOWORLD=0 bash "$root/diy-part1.sh"
cmp original feeds.conf.default
ENABLE_HELLOWORLD=1 bash "$root/diy-part1.sh"
ENABLE_HELLOWORLD=1 bash "$root/diy-part1.sh"
[[ $(grep -c '^src-git helloworld ' feeds.conf.default) == 1 ]]
cp original feeds.conf
ENABLE_HELLOWORLD=1 bash "$root/diy-part1.sh"
[[ $(grep -c '^src-git helloworld ' feeds.conf) == 1 ]]
printf 'src-git helloworld https://example.invalid/other\n' > feeds.conf
if ENABLE_HELLOWORLD=1 bash "$root/diy-part1.sh"; then exit 1; fi
mkdir -p include scripts
touch include/toplevel.mk scripts/feeds
chmod +x scripts/feeds
ENABLE_HELLOWORLD=0 bash "$root/diy-part2.sh"
if ENABLE_HELLOWORLD=1 bash "$root/diy-part2.sh"; then exit 1; fi
mkdir -p feeds/helloworld
ENABLE_HELLOWORLD=1 bash "$root/diy-part2.sh"
echo "Shell syntax and feed setup fixture tests passed."
