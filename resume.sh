#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for trial in 1 4095 4096 8192 lost; do
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/resume.py "$1"' lab "$trial"
done
