#!/bin/bash
set -euo pipefail
export LC_ALL=C
d=$(mktemp -d)
out=bin/ao/results
mkdir -p "$out" "$d/lib"
while read -r hash file; do
  a=${file%-4.2.22.Final*}
  curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/io/netty/$a/4.2.22.Final/$file" -o "$d/lib/$file"
  echo "$hash  $d/lib/$file" | sha256sum -c -
done < kernel_lab/an/sha256
exported=java.base/jdk.internal.org.objectweb.asm=ALL-UNNAMED
sed -e 's/closeAt=bytes();/{ Span.e.begin(); closeAt=bytes(); }/' \
    -e '/long cost=bytes()-closeAt;/a\        Span.e.end();' \
    -e '/long predicted=/a\            Span.save(ordinal,cost,predicted);' \
    -e '/if(mode.startsWith("order")) {/a\            Span.start();' \
    -e '/for(int i=0;i<anomalies/i\            Span.stop();' kernel_lab/an/Echo.java > "$d/Echo.java"
javac --add-exports "$exported" -cp "$d/lib/*" -d "$d/base" kernel_lab/an/Patch.java "$d/Echo.java" kernel_lab/ao/*.java
java --add-exports "$exported" -cp "$d/base:$d/lib/*" an.Patch "$d/alloc" "$d/probe" "$d/lifecycle"
{ uname -srm; java -version 2>&1; } > "$out/env.txt"
for mode in normal full; do
  args=()
  if [[ $mode == full ]]; then args=(-XX:-UseTLAB); fi
  java -Xbatch -Xms768m -Xmx768m "${args[@]}" -Ddest="$d/span.jfr" --add-opens=java.base/java.lang=ALL-UNNAMED -cp "$d/probe:$d/alloc:$d/base:$d/lib/*" an.Echo order-sync > "$out/$mode.csv" 2> "$out/$mode.log" || { tail -50 "$out/$mode.log"; exit 1; }
  java -Xmx1g -cp "$d/base" an.Inspect "$d/span.jfr" > "$out/$mode.txt"
  head -10 "$out/$mode.txt"
done
