#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export TRIAL=${1:-03-A}
if [[ $TRIAL == 03-E ]]; then
    for mode in idle 03-C 03-D 03-D idle 03-C 03-C 03-D idle; do
        echo "mode=$mode"
        MEASURE_RTT=1 bash "$0" "$mode"
    done
    exit
fi
[[ $TRIAL =~ ^03-[A-D]$ || $TRIAL == idle ]] || exit 2
exec unshare -n bash -euo pipefail <<'LAB'
ip link set lo up
tmp=$(mktemp -d)
trap 'for pid in ${client:-} ${cap:-} ${server:-}; do kill "$pid" 2>/dev/null || true; done; wait || true; rm -f "$tmp"/{server,packets,stats,client}; rmdir "$tmp"' EXIT
touch "$tmp"/{server,stats}
java -Xmx128m -XX:MaxDirectMemorySize=128m -Djava.net.preferIPv4Stack=true -cp 'server/build/install/server/lib/*' lab.server.Pressure >"$tmp/server" 2>&1 &
server=$!
for i in {1..120}; do
    grep -q READY "$tmp/server" && break
    sleep .05
done
grep -q READY "$tmp/server" || { cat "$tmp/server"; exit 1; }
if [[ $TRIAL == 03-[CD] || $TRIAL == idle ]]; then
    uname -r
    bin/pressure >"$tmp/client"
    sort -sn "$tmp/server" "$tmp/client" | grep '^[0-9]'
    if [[ $TRIAL != idle ]]; then grep -q 'drained=2000' "$tmp/server"; fi
    exit
fi
tcpdump -i lo -nn -tt -K -l 'tcp port 20003 and port 9001' >"$tmp/packets" 2>"$tmp/stats" &
cap=$!
for i in {1..60}; do
    grep -q 'listening on' "$tmp/stats" && break
    sleep .05
done
grep -q 'listening on' "$tmp/stats"
bin/pressure >"$tmp/client" &
client=$!
sleep 1
uname -r
date +%s%3N
ss -nt '( sport = :20003 or dport = :20003 )'
wait "$client"
client=
sleep 1.3
kill -INT "$cap"
wait "$cap"
cap=
sort -sn "$tmp/server" "$tmp/client" | grep '^[0-9]'
awk '/win 0,/{if(!seen++) print "first zero window:", $0} /9001 > .*20003:.*length [1-9]/{last=$0} /20003 > .*9001:.*ack /{ack=$0} END{print "last data:",last; print "last client ACK:",ack; exit !seen}' "$tmp/packets"
cat "$tmp/stats"
grep -q 'future success=true' "$tmp/server"
LAB
