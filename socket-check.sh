#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
unset MEASURE_RTT
for TRIAL in 03-A 03-B; do
    export TRIAL
    unshare -n bash -euo pipefail <<'LAB'
ip link set lo up
echo "$TRIAL"
python3 - <<'PY'
import socket
for n in (8192, 524288):
    with socket.socket() as s:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_SNDBUF, n)
        print("request", n, "Linux getsockopt", s.getsockopt(socket.SOL_SOCKET, socket.SO_SNDBUF))
PY
tmp=$(mktemp -d)
trap 'for pid in ${server:-} ${client:-}; do kill "$pid" 2>/dev/null || true; done; wait || true; rm -f "$tmp"/{server,client}; rmdir "$tmp"' EXIT
touch "$tmp/server"
java -Xmx128m -XX:MaxDirectMemorySize=128m -Djava.net.preferIPv4Stack=true -cp 'server/build/install/server/lib/*' lab.server.Pressure >"$tmp/server" 2>&1 &
server=$!
for i in {1..100}; do
    grep -q READY "$tmp/server" && break
    sleep .05
done
grep -q READY "$tmp/server"
bin/pressure >"$tmp/client" &
client=$!
sleep 1.2
ss -ntmi '( sport = :20003 or dport = :20003 )' | sed 's/[[:space:]]*$//'
wait "$client"
client=
sleep .2
sort -sn "$tmp/server" "$tmp/client" | grep '^[0-9]'
grep -q 'bytes read 131072' "$tmp/client"
grep -q 'future success=true' "$tmp/server"
LAB
done
