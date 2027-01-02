#!/bin/bash
source kernel_lab/be/build.sh
javac -proc:none -cp "$cp" -d "$d/classes" kernel_lab/bb/Arena.java
cd "$out"
# Counterbalance cells within each runner and rotate the starting cell.
cells=(hit192 hit48 miss192)
for pair in 1 2; do
    arms="original refresh"
    if (( ($1+pair)%2 )); then arms="refresh original"; fi
    for i in 0 1 2; do
        cell=${cells[$(( (3+$1+(pair==1?i:2-i))%3 ))]}
        policy=${cell%%[0-9]*}
        warm=${cell#$policy}
        for arm in $arms; do
            echo "$pair $cell $arm $(nproc) $(head -1 /proc/stat)" >> cpu.txt
            java "${java_opts[@]}" -Dwarm="$warm" -Dio.netty.leakDetection.level=advanced \
              -cp "$d/$arm:$cp" lab.Arena 1000 160 1 "$policy" pooled "$pair" "$arm" >> "$cell.csv"
            echo "$pair $cell $arm $(nproc) $(head -1 /proc/stat)" >> cpu.txt
        done
    done
done
