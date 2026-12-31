#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for trial in 1 2 3; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/rto.py "$1"' lab "$trial"
done
