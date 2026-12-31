#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export TRIAL=03-F
unset MEASURE_RTT
uname -r
java -version 2>&1
run_case() {
    export CHUNK=$1 MODE=$2
    unshare -n bash -euo pipefail <<'LAB'
ip link set lo up
tmp=$(mktemp -d)
cleanup() {
    for pid in ${server:-} ${client:-}; do kill "$pid" 2>/dev/null || true; done
    wait || true
    rm -f "$tmp"/{server,client}
    rmdir "$tmp"
}
trap cleanup EXIT
opts=()
extra=()
case "$MODE" in
    layout) extra=(layout) ;;
    wide) opts=(-XX:-UseCompressedOops -XX:-UseCompressedClassPointers); extra=(layout) ;;
    zero) opts=(-Dio.netty.transport.outboundBufferEntrySizeOverhead=0) ;;
esac
echo "mode=$MODE chunk=$CHUNK"
touch "$tmp/server"
java -Xmx128m -XX:MaxDirectMemorySize=128m -Djava.net.preferIPv4Stack=true \
    -javaagent:server/build/probe/probe.jar "${opts[@]}" -cp 'server/build/probe/*' \
    lab.probe.Fragmentation "$CHUNK" "${extra[@]}" >"$tmp/server" 2>&1 &
server=$!
for i in {1..200}; do
    grep -q '^READY' "$tmp/server" && break
    kill -0 "$server" 2>/dev/null || break
    sleep .05
done
grep -q '^READY' "$tmp/server" || { cat "$tmp/server"; exit 1; }
bin/pressure >"$tmp/client" &
client=$!
sleep 1.2
ss -ntm '( sport = :20003 or dport = :20003 )' | sed 's/[[:space:]]*$//'
wait "$client"
client=
for i in {1..50}; do
    grep -q 'verified drained' "$tmp/server" && break
    sleep .05
done
cat "$tmp/client"
grep -vE 'MacAddressUtil|^WARNING: Failed to find a usable hardware address' "$tmp/server"
grep -q 'bytes read 131072' "$tmp/client"
for phase in queued stalled drained; do grep -q "verified $phase" "$tmp/server"; done
LAB
}
run_case 131072 layout
for size in 16384 1024 128 32; do run_case "$size" standard; done
run_case 128 zero
run_case 128 wide
