#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p bin
: >bin/server.log
: >bin/client.log
java -cp 'server/build/install/server/lib/*' lab.server.Main >bin/server.log 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true; wait "$server" || true' EXIT
for i in {1..100}; do
    grep -q READY bin/server.log && break
    sleep .1
done
grep READY bin/server.log || { cat bin/server.log; exit 1; }
bin/probe >bin/client.log 2>&1 &
client=$!
for i in {1..100}; do
    [[ $(grep -c '^new=' bin/client.log || true) == 2 ]] && break
    sleep .1
done
sleep 1
echo 'During pause'
ss -lnt 'sport = :9000'
ss -nt 'sport = :9000'
wait "$client" || { cat bin/client.log; exit 1; }
echo 'After probe'
ss -lnt 'sport = :9000'
cat bin/server.log bin/client.log
