#!/bin/bash
source kernel_lab/be/build.sh
alloc=$1
clients=$2
javac -proc:none -cp "$cp" -d "$d/classes" kernel_lab/bb/Arena.java kernel_lab/be/Audit.java
sed -e '/measurement start/a\                Audit.active=phase==1;' \
    -e '/measurement end/a\                Audit.active=false;' \
    -e '/measurement counters/a\                Audit.report();' kernel_lab/bb/Arena.java > "$d/Arena.java"
javac -proc:none -cp "$cp" -d "$d/audit" "$d/Arena.java"
for arm in original refresh drop; do
    if [[ $arm == drop ]]; then
        sed '/if (!headUpdater.compareAndSet(this, oldHead, newHead)) {/a\                    lab.Audit.done(1, false);
        /^                if (dropped) {/i\                lab.Audit.done(0, true);' "$d/$arm/$path" > "$d/ResourceLeakDetector.java"
        test "$(grep -c lab.Audit.done "$d/ResourceLeakDetector.java")" = 2
    else
        sed '/TraceRecord newHead[ ;]/a\                int failures = -1;
        /} while (!headUpdater.compareAndSet(this, oldHead, newHead));/i\                    failures++;
        /} while (!headUpdater.compareAndSet(this, oldHead, newHead));/a\                lab.Audit.done(failures, true);' "$d/$arm/$path" > "$d/ResourceLeakDetector.java"
    fi
    javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/check-$arm" "$d/ResourceLeakDetector.java"
done
rounds=1024
warm=256
if [[ $clients == 1000 ]]; then rounds=160; warm=48; fi
for mode in hit audit miss; do
    for fork in {1..6}; do
        if [[ $mode != hit && $fork -gt 3 ]]; then break; fi
        case $fork in
            1) arms='original refresh drop';;
            2) arms='refresh drop original';;
            3) arms='drop original refresh';;
            4) arms='drop refresh original';;
            5) arms='refresh original drop';;
            6) arms='original drop refresh';;
        esac
        for arm in $arms; do
            policy=$mode
            classes="$d/$arm:$cp"
            if [[ $mode == audit ]]; then
                policy=hit
                classes="$d/check-$arm:$d/audit:$cp"
            fi
            java "${java_opts[@]}" -Dwarm="$warm" -Dio.netty.leakDetection.level=advanced -cp "$classes" \
                lab.Arena "$clients" "$rounds" 1 "$policy" "$alloc" "$fork" "$arm" | tee -a "$out/$mode.csv"
        done
    done
done
