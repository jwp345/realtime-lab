#!/bin/bash
source kernel_lab/be/build.sh
javac -proc:none -cp "$cp" -d "$d/classes" kernel_lab/bb/Arena.java kernel_lab/bi/Open.java
cd "$out"
for pair in 1 2; do
    arms="original refresh"
    if (( ($1+pair)%2 )); then arms="refresh original"; fi
    for arm in $arms; do
        echo "$pair $arm" >> order.txt
        timeout 100 java "${java_opts[@]}" -Dio.netty.leakDetection.level=advanced \
          -cp "$d/$arm:$cp" lab.Open "$pair-$arm.gz" >> checks.txt
    done
done
