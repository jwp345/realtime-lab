#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
i=0
for mode in cold warm warm cold; do
    i=$((i+1))
    LAB_INIT=$mode unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/latency.py "$@"' lab "C$mode" "$i" "$tmp"
done
