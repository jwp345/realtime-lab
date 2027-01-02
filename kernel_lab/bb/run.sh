#!/bin/bash
lab=bb
source kernel_lab/bb/setup.sh
alloc=$1
clients=$2
sed -e '/measurement start/a\                Count.active=phase==1;' \
    -e '/measurement end/a\                Count.active=false;' \
    -e '/measurement counters/a\                Count.report();' kernel_lab/bb/Arena.java > "$d/Arena.java"
javac -proc:none -cp "$cp" -d "$d/classes" "$d/Arena.java" kernel_lab/bb/Count.java
for arm in original refresh; do
    src="$d/$arm/$path"
    mkdir -p "$(dirname "$src")"
    cp "$d/$path" "$src"
    if [[ $arm == refresh ]]; then
        tr -d '\r' < kernel_lab/av/refresh.patch | patch -F0 --batch -d "$d/$arm" -p1
        test "$(git hash-object "$src")" = 6c86936eb27142a8f6d81a495ac86a816cb37044
    fi
    sed -i '/TraceRecord newHead[ ;]/a\                int failures = -1;
        /} while (!headUpdater.compareAndSet(this, oldHead, newHead));/i\                    failures++;
        /} while (!headUpdater.compareAndSet(this, oldHead, newHead));/a\                lab.Count.done(failures);' "$src"
    grep -q lab.Count.done "$src"
    javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/$arm" "$src"
done
rounds=512
warm=128
if [[ $clients == 1000 ]]; then rounds=128; warm=32; fi
for fork in 1 2 3; do
    for cfg in simple:natural simple:fresh advanced:natural advanced:fresh advanced:hit paranoid:natural paranoid:fresh; do
        arms=original
        if [[ $cfg == advanced:hit || $cfg == paranoid:* ]]; then
            arms="original refresh"
            if [[ $fork == 2 ]]; then arms="refresh original"; fi
        fi
        for arm in $arms; do
            java "${java_opts[@]}" -Dwarm="$warm" -Dio.netty.leakDetection.level="${cfg%:*}" -cp "$d/$arm:$cp" \
                lab.Arena "$clients" "$rounds" 1 "${cfg#*:}" "$alloc" "$fork" "$arm" | tee -a "$out/data.csv"
        done
    done
done
