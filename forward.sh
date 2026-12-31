#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for n in 1 3072 3073 4096; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/forward.py "$1"' lab "$n"
done
