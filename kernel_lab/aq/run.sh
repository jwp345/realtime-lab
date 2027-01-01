#!/bin/bash
set -euo pipefail
export LC_ALL=C
d=$(mktemp -d)
out=bin/aq/results/${1:-levels}
mkdir -p "$out" "$d/lib"
while read -r hash file; do
  a=${file%-4.2.22.Final*}
  curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/io/netty/$a/4.2.22.Final/$file" -o "$d/lib/$file"
  echo "$hash  $d/lib/$file" | sha256sum -c -
done < kernel_lab/an/sha256
javac -cp "$d/lib/*" -d "$d/base" kernel_lab/aq/Server.java
gcc -O2 -Wall -Werror kernel_lab/aq/client.c -o "$d/client"
{ uname -srm; java -version 2>&1; nproc; grep -m1 'model name' /proc/cpuinfo; if [[ -r /sys/fs/cgroup/cpu.max ]]; then cat /sys/fs/cgroup/cpu.max; fi; } | tee "$out/env.txt"
for fork in 1 2 3; do
  case $fork in
    1) levels="DISABLED SIMPLE ADVANCED PARANOID";;
    2) levels="PARANOID ADVANCED SIMPLE DISABLED";;
    3) levels="ADVANCED DISABLED PARANOID SIMPLE";;
  esac
  if [[ ${1:-levels} == controls ]]; then
    case $fork in
      1) levels="PARANOID REF ZERO";;
      2) levels="ZERO PARANOID REF";;
      3) levels="REF ZERO PARANOID";;
    esac
  fi
  for arm in $levels; do
    level=$arm
    opts=()
    case $arm in
      REF) level=PARANOID; opts=(-Dio.netty.leakDetection.acquireAndReleaseOnly=true);;
      ZERO) level=PARANOID; opts=(-Dio.netty.leakDetection.targetRecords=0);;
    esac
    p="$out/$fork-$arm"
    timeout 80s java -Xms256m -Xmx256m -XX:+UseG1GC -Xlog:gc:file="$p.gc":uptimemillis \
      -Dio.netty.leakDetection.level="$level" "${opts[@]}" -cp "$d/base:$d/lib/*" aq.Server "$level" "$d/client" "$p" | tee "$p.csv"
  done
done
