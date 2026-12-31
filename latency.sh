#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p bin
out=$(mktemp -d bin/latency.XXXXXXXX)
echo "Intermediate data: $out" >&2
echo 'run,mode,worker,id,start_ns,rtt_ns,go_tx_ns,dispatch_ns,echo_ns,go_rx_ns,active_ns,setup_ns,tick_ns,alloc_ns,write_ns,tail_ns,stats_ns,print_ns,off_cpu_ns' > "$out/rows"
i=0
for mode in idle C D C2 D2 Cq Dq Cw D2 Cq D idle Cw Dq C2 C C2 Dq C D2 D Cq Cw idle; do
    i=$((i+1))
    unshare -n bash -euc 'ip link set lo up; exec python3 -B kernel_lab/latency.py "$@"' lab "$mode" "$i" "$out/$i.csv" > "$out/$i.txt"
    cat "$out/$i.txt"
    cat "$out/$i.csv" >> "$out/rows"
done
gzip -n -c "$out/rows" > results/03-P.csv.gz
