#!/bin/bash
# Inspect socket setup only in a separate namespace, never in an RTT run.
set -eu
test "$(readlink /proc/self/ns/net)" != "$(readlink /proc/1/ns/net)"
ip link set lo up
tcpdump --version 2>&1 | head -2
timeout -s INT 2 strace -e trace=setsockopt tcpdump --immediate-mode -s 128 -B 4096 -i lo -nn -tt -K --time-stamp-precision=nano tcp port 9002 2>&1 |
    grep -E 'PACKET_(VERSION|RX_RING)|SO_ATTACH_FILTER|listening on' | sed -E 's/0x[0-9a-f]+/ADDR/g'
