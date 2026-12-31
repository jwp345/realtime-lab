#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for arg in 500 0; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/drops.py "$1"' lab "$arg"
done
