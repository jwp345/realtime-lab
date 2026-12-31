#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for ms in 0 100 500 1000 1500; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/ack_limit.py "$1"' lab "$ms"
done
