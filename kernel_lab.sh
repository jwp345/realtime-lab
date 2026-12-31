#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
exec unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/run.py'
