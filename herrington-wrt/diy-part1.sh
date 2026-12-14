#!/usr/bin/env bash
# Herrington WRT — optional feed setup
set -euo pipefail
[[ -f feeds.conf.default ]] || { echo "Run from the OpenWrt source root." >&2; exit 1; }
case "${ENABLE_HELLOWORLD:-0}" in
  0) exit 0 ;;
  1) ;;
  *) echo "ENABLE_HELLOWORLD must be 0 or 1." >&2; exit 2 ;;
esac
feed=feeds.conf.default
[[ ! -f feeds.conf ]] || feed=feeds.conf
line='src-git helloworld https://github.com/fw876/helloworld.git'
if grep -Fxq "$line" "$feed"; then exit 0; fi
if grep -Eq '^[[:space:]]*src-[^[:space:]]+[[:space:]]+helloworld([[:space:]]|$)' "$feed"; then
  echo "A different helloworld feed already exists; review it first." >&2
  exit 1
fi
printf '\n%s\n' "$line" >> "$feed"
