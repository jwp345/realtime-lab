#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
case ${1:-03-G} in
    03-G) exec unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/run.py' ;;
    03-H)
        for rcv in 8192 4096 16384; do
            unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/window.py "$1"' lab "$rcv"
        done ;;
    *) exit 2 ;;
esac
