#!/bin/bash
set -euo pipefail
export LC_ALL=C
d=$(mktemp -d)
out=bin/an/results
mkdir -p "$out" "$d/lib"
while read -r hash file; do
  a=${file%-4.2.22.Final*}
  curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/io/netty/$a/4.2.22.Final/$file" -o "$d/lib/$file"
  echo "$hash  $d/lib/$file" | sha256sum -c -
done < kernel_lab/an/sha256
exported=java.base/jdk.internal.org.objectweb.asm=ALL-UNNAMED
javac --add-exports "$exported" -cp "$d/lib/*" -d "$d/base" kernel_lab/an/*.java
java --add-exports "$exported" -cp "$d/base:$d/lib/*" an.Patch "$d/alloc" "$d/probe" "$d/lifecycle"
{ uname -srm; java -version 2>&1; } > "$out/env.txt"
for fork in 1 2; do
  for mode in probe alloc-on alloc-off plain-on plain-off record plain-zero order-base order-swap order-warm sites order-c1 order-int order-sync; do
    args=()
    cp="$d/base:$d/lib/*"
    case $mode in
      probe) cp="$d/lifecycle:$d/probe:$d/alloc:$cp";;
      record|order-*|sites) cp="$d/probe:$d/alloc:$cp";;
      plain-zero) args=(-Dio.netty.leakDetection.targetRecords=0);;
      alloc-*) cp="$d/alloc:$cp";;
    esac
    case $mode in
      order-int) args=(-Xint);;
      order-c1) args=(-XX:TieredStopAtLevel=1);;
      order-sync) args=(-Xbatch);;
    esac
    echo "fork $fork $mode"
    file="$out/$fork-$mode"
    java -Xms768m -Xmx768m "${args[@]}" --add-opens=java.base/java.lang=ALL-UNNAMED -cp "$cp" an.Echo "$mode" > "$file.csv" 2> "$file.log" || { tail -50 "$file.log"; exit 1; }
    head -3 "$file.csv"
  done
done
python3 kernel_lab/an/verify.py "$out" > "$out/summary.csv"
