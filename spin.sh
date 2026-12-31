#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
uname -srmo
for version in 4.1.142.Final 4.2.22.Final; do
    dir="server/build/spin/$version"
    timeout 40 java -Djava.net.preferIPv4Stack=true -cp "$dir:$dir/*" lab.spin.Spin
done
