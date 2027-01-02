#!/bin/bash
lab=bc
source kernel_lab/bb/setup.sh
javac -proc:none -cp "$cp" -d "$d/classes" kernel_lab/bb/Arena.java
for run in {1..16}; do
    java "${java_opts[@]}" -Dwarm=256 -Dio.netty.leakDetection.level=advanced -cp "$cp" \
        lab.Arena 100 1024 16 natural unpooled "$1-$run" stock 2>"$d/stderr" | tee -a "$out/data.csv" || { cat "$d/stderr"; exit 1; }
    grep '^KEY,' "$d/stderr" >> "$out/keys.csv"
    test "$(grep -c ^KEY, "$d/stderr")" = 16
done
