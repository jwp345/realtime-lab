#!/bin/bash
lab=bf
source kernel_lab/bb/setup.sh
python3 kernel_lab/bf/barrier.py "$d/Leaks.java"
javac -proc:none -cp "$cp" -d "$d/classes" "$d/Leaks.java"
for arm in original refresh; do
    src="$d/$arm/$path"
    mkdir -p "$(dirname "$src")"
    cp "$d/$path" "$src"
    if [[ $arm == refresh ]]; then
        tr -d '\r' < kernel_lab/av/refresh.patch | patch -F0 --batch -d "$d/$arm" -p1
        test "$(git hash-object "$src")" = 6c86936eb27142a8f6d81a495ac86a816cb37044
    fi
    javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/$arm" "$src"
done
cd "$out"
for rep in 1 2; do
    arms="original refresh"
    if [[ $rep == 2 ]]; then arms="refresh original"; fi
    for arm in $arms; do
        java -Xms128m -Xmx256m -Dio.netty.leakDetection.level=paranoid -Dio.netty.leakDetection.targetRecords=4 \
            -Dseed="$1-$rep" -cp "$d/$arm:$cp" lab.Leaks "$rep-$arm" quality > "$rep-$arm.csv"
    done
done
