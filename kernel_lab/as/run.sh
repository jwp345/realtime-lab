#!/bin/bash
set -euo pipefail
export LC_ALL=C
d=$(mktemp -d)
out=bin/as/results
mkdir -p "$out"
jar=netty-common-4.2.22.Final.jar
curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/io/netty/netty-common/4.2.22.Final/$jar" -o "$d/$jar"
echo "89899df1c280adbc22199d1c3434275a76de449ca168dd4bb6c7d4c81305bf93  $d/$jar" | sha256sum -c -
exp=java.base/jdk.internal.org.objectweb.asm=ALL-UNNAMED
buf=netty-buffer-4.2.22.Final.jar
curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/io/netty/netty-buffer/4.2.22.Final/$buf" -o "$d/$buf"
echo "b87a94d774976f7e72bc4b4487343b5cdef992ff92364407e5559466414e2777  $d/$buf" | sha256sum -c -
javac --add-exports "$exp" -cp "$d/$jar:$d/$buf" -d "$d/base" kernel_lab/as/*.java
java --add-exports "$exp" -cp "$d/base:$d/$jar" lab.Patch "$d/patch"
{ uname -srm; java -version 2>&1; nproc; grep -m1 'model name' /proc/cpuinfo; } > "$out/env.txt"
for fork in 1 2 3; do
  java -Xms512m -Xmx512m -XX:+UseG1GC -Dio.netty.leakDetection.level=paranoid -cp "$d/base:$d/$jar:$d/$buf" lab.Views "$fork" | tee "$out/$fork-views.csv"
  if [[ ${1:-all} == views ]]; then continue; fi
  modes="plain probe"
  if [[ $fork == 2 ]]; then modes="probe plain"; fi
  for mode in $modes bytes hint nostack; do
    cp="$d/base:$d/$jar"
    opts=()
    main=(lab.Race "$fork")
    case $mode in
      bytes|hint|nostack) main=(lab.Tail "$mode");;
    esac
    if [[ $mode == nostack ]]; then opts=(-XX:-StackTraceInThrowable); fi
    if [[ $mode == probe ]]; then cp="$d/patch:$cp"; opts=(-Dprobe=true); fi
    java -Xms512m -Xmx512m -XX:+UseG1GC --add-opens=java.base/java.lang=ALL-UNNAMED \
      -Dio.netty.leakDetection.targetRecords=4 "${opts[@]}" -cp "$cp" "${main[@]}" | tee "$out/$fork-$mode.csv"
  done
done
