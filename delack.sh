#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for arg in default quick read default quick read; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/delack.py "$1"' lab "$arg"
done
