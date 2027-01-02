#!/bin/bash
source kernel_lab/be/build.sh
javac -proc:none -cp "$cp" -d "$d/classes" kernel_lab/be/Leaks.java
cd "$out"
for arm in original refresh drop; do
    for task in quality dedup; do
        java -Xms128m -Xmx256m -Dio.netty.leakDetection.level=paranoid -Dio.netty.leakDetection.targetRecords="$1" \
            -cp "$d/$arm:$cp" lab.Leaks "$arm-$task" "$task"
    done
done
