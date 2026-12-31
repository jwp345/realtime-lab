#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
# Always isolate loopback and TCP counters from the host.
exec unshare --net bash -eu -o pipefail <<'LAB'
ip link set lo up
tmp=$(mktemp -d)
: >"$tmp/server"
: >"$tmp/stats"
trap 'kill "$server" 2>/dev/null || true; if [[ -n ${capture:-} ]]; then kill "$capture" 2>/dev/null || true; fi; wait || true; rm -f "$tmp"/{server,trace,stats}; rmdir "$tmp"' EXIT
java -Djava.net.preferIPv4Stack=true -cp 'server/build/install/server/lib/*' lab.server.Main 10 >"$tmp/server" 2>&1 &
server=$!
for i in {1..100}; do
    grep -q READY "$tmp/server" && break
    sleep .1
done
grep READY "$tmp/server" || { cat "$tmp/server"; exit 1; }
uname -r
echo "tcp_abort_on_overflow=$(cat /proc/sys/net/ipv4/tcp_abort_on_overflow)"
stats() { nstat -asz | awk '/^TcpExtListen(Overflows|Drops) / {print $1,$2}'; }
stats
tcpdump -i lo -nn -ttttt -K -l 'tcp port 20002 and port 9000' >"$tmp/trace" 2>"$tmp/stats" &
capture=$!
for i in {1..50}; do
    grep -q 'listening on' "$tmp/stats" && break
    sleep .05
done
grep -q 'listening on' "$tmp/stats"
timeout 45 bin/queue
sleep 2
kill -INT "$capture"
wait "$capture"
capture=
stats
grep -E 'Boss task|:20002$' "$tmp/server"
cat "$tmp/trace" "$tmp/stats"
grep -q 'length 1$' "$tmp/trace"
LAB
