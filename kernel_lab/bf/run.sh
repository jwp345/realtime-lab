#!/bin/bash
lab=bf
source kernel_lab/bb/setup.sh
job=$1
python3 kernel_lab/bf/recover.py "$d/history"
javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/classes" kernel_lab/bf/Events.java
for arm in original refresh; do
    src="$d/$arm/$path"
    mkdir -p "$(dirname "$src")"
    cp "$d/$path" "$src"
    if [[ $arm == refresh ]]; then
        tr -d '\r' < kernel_lab/av/refresh.patch | patch -F0 --batch -d "$d/$arm" -p1
        test "$(git hash-object "$src")" = 6c86936eb27142a8f6d81a495ac86a816cb37044
    fi
    python3 kernel_lab/bf/instrument.py "$d" "$src"
    javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/$arm" "$src"
    javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/trace-$arm" "$d/ResourceLeakDetector.java"
done
javac -proc:none -cp "$cp" -d "$d/plain" kernel_lab/be/Leaks.java
javac -proc:none -cp "$cp" -d "$d/classes" "$d/Leaks.java"
cd "$out"
opts=(-Xms128m -Xmx256m -Dio.netty.leakDetection.level=paranoid -Dio.netty.leakDetection.targetRecords=4)
if [[ $job == replay ]]; then
    for plan in original refresh; do
        for arm in original refresh; do
            java "${opts[@]}" -Dplan="$d/history/$plan.csv" -cp "$d/trace-$arm:$cp" lab.Leaks "$plan-$arm" quality
        done
    done
else
    for rep in 1 2; do
        arms="original refresh"
        if [[ $rep == 2 ]]; then arms="refresh original"; fi
        for arm in $arms; do
            java "${opts[@]}" -cp "$d/plain:$d/$arm:$cp" lab.Leaks "plain-$rep-$arm" quality
            java "${opts[@]}" -cp "$d/trace-$arm:$cp" lab.Leaks "trace-$rep-$arm" quality
        done
    done
fi
