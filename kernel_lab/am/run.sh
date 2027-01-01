#!/bin/bash
set -euo pipefail
source kernel_lab/al/run.sh prepare-am
out=bin/am/results
mkdir -p "$out"
cp bin/al/results/check.txt "$out/"
curl -fsSL --retry 3 https://repo.maven.apache.org/maven2/org/openjdk/jol/jol-core/0.17/jol-core-0.17.jar -o "$p/jol.jar"
echo "bd73d9ad265d8478ccde06130200877f3a4f0a6e2d44e7fb8cbb2e6f4104cbdc  $p/jol.jar" | sha256sum -c -
cp="$p/candidate:$libs:$p/jol.jar"
javac --release 21 -cp "$cp" -processorpath "$libs" -processor org.openjdk.jmh.generators.BenchmarkProcessor -d "$p/am" kernel_lab/am/*.java
opens='--add-opens=java.base/java.lang=ALL-UNNAMED'
java -Xms768m -Xmx768m -XX:+PrintFlagsFinal -version 2>&1 | grep -E 'ObjectAlignmentInBytes|UseCompressed|StackTraceInThrowable|MaxJavaStackTraceDepth' >> "$out/check.txt"
echo "Premain-Class: lab.Layout" > "$p/manifest"
jar cfm "$p/agent.jar" "$p/manifest" -C "$p/am" lab/Layout.class
java -Xms768m -Xmx768m -javaagent:"$p/agent.jar" "$opens" --add-opens=java.base/java.util.concurrent=ALL-UNNAMED -cp "$p/am:$cp" lab.Layout | tee "$out/layout.txt"
if [[ ${1:-all} == layout ]]; then exit 0; fi
java -cp "$cp" io.netty.microbench.util.Run "$out/replay.json" 2 true > "$p/replay.log" || { tail -80 "$p/replay.log"; exit 1; }
jmh() {
  java -cp "$p/am:$cp" org.openjdk.jmh.Main 'lab.Depth.lifecycle' -f 2 -t 1 -wi 3 -w 250ms -i 5 -r 250ms -prof gc -bm avgt -tu ns -foe true -rf json -rff "$out/$1.json" -jvmArgs "-Xms768m -Xmx768m $opens $2" "${@:3}" | tee "$p/$1.log" | tail -20
  grep -o 'DEPTH target=.*' "$p/$1.log" > "$out/$1-depths.txt"
}
jmh depth ''
jmh nostack '-XX:-StackTraceInThrowable' -p target=0
