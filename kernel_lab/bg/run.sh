#!/bin/bash
source kernel_lab/be/build.sh
python3 kernel_lab/bf/barrier.py "$d/Leaks.java"
javac -proc:none -cp "$cp" -d "$d/classes" "$d/Leaks.java"
cd "$out"
for pair in 1 2; do
    arms="original refresh"
    if (( ($1+pair)%2 )); then arms="refresh original"; fi
    for arm in $arms; do
        echo "$pair $arm" >> order.txt
        java -Xms128m -Xmx256m -Dio.netty.leakDetection.level=paranoid -Dio.netty.leakDetection.targetRecords=4 \
          -Dseed="bg-$1-$pair" -cp "$d/$arm:$cp" lab.Leaks "$pair-$arm" quality > "$pair-$arm.csv"
    done
done
