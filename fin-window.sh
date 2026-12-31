#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for arg in 4096 8192 16384; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/fin_window.py "$1"' lab "$arg"
done
