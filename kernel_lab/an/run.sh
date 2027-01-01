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
java --add-exports "$exported" -cp "$d/base:$d/lib/*" an.Patch "$d/alloc" "$d/probe"
{ uname -srm; java -version 2>&1; } > "$out/env.txt"
for fork in 1 2; do
  for mode in probe alloc-on alloc-off plain-on plain-off; do
    cp="$d/base:$d/lib/*"
    case $mode in
      probe) cp="$d/probe:$d/alloc:$cp";;
      alloc-*) cp="$d/alloc:$cp";;
    esac
    echo "fork $fork $mode"
    file="$out/$fork-$mode"
    java -Xms768m -Xmx768m --add-opens=java.base/java.lang=ALL-UNNAMED -cp "$cp" an.Echo "$mode" > "$file.csv" 2> "$file.log" || { tail -50 "$file.log"; exit 1; }
    head -3 "$file.csv"
  done
done
