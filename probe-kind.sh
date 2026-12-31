#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for kind in persist keepalive; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/kind.py "$1"' lab "$kind"
done
