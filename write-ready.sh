#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for trial in 16:131072 1:131072 16:32768; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/readiness.py "$1"' lab "$trial"
done
