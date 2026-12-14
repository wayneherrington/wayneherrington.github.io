#!/usr/bin/env bash
# Herrington WRT — post-feed checks
set -euo pipefail
[[ -f include/toplevel.mk && -x scripts/feeds ]] || { echo "Invalid OpenWrt tree." >&2; exit 1; }
if [[ "${ENABLE_HELLOWORLD:-0}" == 1 ]]; then
  [[ -d feeds/helloworld ]] || { echo "Requested helloworld feed was not installed." >&2; exit 1; }
fi
echo "Post-feed checks passed."
