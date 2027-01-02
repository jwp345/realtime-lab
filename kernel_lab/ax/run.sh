#!/bin/bash
set -euo pipefail
export LC_ALL=C
p=$(mktemp -d)
out=bin/ax/results
mkdir -p "$out" "$p/lib"
for a in org/jetbrains/annotations/26.0.2/annotations-26.0.2.jar \
         org/assertj/assertj-core/3.27.3/assertj-core-3.27.3.jar \
         org/openjdk/jmh/jmh-core/1.36/jmh-core-1.36.jar \
         org/openjdk/jmh/jmh-generator-annprocess/1.36/jmh-generator-annprocess-1.36.jar \
         org/apache/commons/commons-math3/3.6.1/commons-math3-3.6.1.jar \
         net/sf/jopt-simple/jopt-simple/5.0.4/jopt-simple-5.0.4.jar \
         org/junit/platform/junit-platform-console-standalone/1.11.4/junit-platform-console-standalone-1.11.4.jar \
         io/netty/netty-common/4.2.22.Final/netty-common-4.2.22.Final.jar; do
  curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/$a" -o "$p/lib/${a##*/}"
done
(cd "$p/lib"; sha256sum -c - <<'HASH'
2037be378980d3ba9333e97955f3b2cde392aa124d04ca73ce2eee6657199297  annotations-26.0.2.jar
5b8a26205f6d5ea60ad9ce65ce4a40a2afe4c48abeec61bd0740a088c24e89f5  assertj-core-3.27.3.jar
f90974e37d0da8886b5c05e6e3e7e20556900d747c5a41c1023b47c3301ea73c  jmh-core-1.36.jar
c2a88cf8be1eb0870732a7b2e669972efc7f33a145998f568096137f16b20d79  jmh-generator-annprocess-1.36.jar
1e56d7b058d28b65abd256b8458e3885b674c1d588fa43cd7d1cbb9c7ef2b308  commons-math3-3.6.1.jar
df26cc58f235f477db07f753ba5a3ab243ebe5789d9f89ecf68dd62ea9a66c28  jopt-simple-5.0.4.jar
b016ef6b1c3454d6d7c2c88ce081dabf289699686af6622d6e4e2e1b54b4a2fc  junit-platform-console-standalone-1.11.4.jar
89899df1c280adbc22199d1c3434275a76de449ca168dd4bb6c7d4c81305bf93  netty-common-4.2.22.Final.jar
HASH
)
libs=$(printf '%s:' "$p"/lib/*.jar)
libs=${libs%:}

path=common/src/main/java/io/netty/util/ResourceLeakDetector.java
curl -fsSL --retry 3 "https://raw.githubusercontent.com/netty/netty/netty-4.2.22.Final/$path" -o "$p/ResourceLeakDetector.java"
test "$(git hash-object "$p/ResourceLeakDetector.java")" = 0705d4cb057c4998c9062b35a8b3e2193a486a6f
{ uname -srm; java -version 2>&1; nproc; grep -m1 'model name' /proc/cpuinfo; } > "$out/env.txt"
for arm in original refresh; do
  dir="$p/$arm"
  mkdir -p "$dir/$(dirname "$path")"
  cp "$p/ResourceLeakDetector.java" "$dir/$path"
  if [[ $arm != original ]]; then
    tr -d '\r' < "kernel_lab/av/$arm.patch" | patch -F0 --batch -d "$dir" -p1
  fi
  git hash-object "$dir/$path" > "$out/$arm.hash"
  javac --release 8 -Xlint:-options -proc:none -cp "$libs" -d "$dir" "$dir/$path"
done
test "$(cat "$out/refresh.hash")" = 6c86936eb27142a8f6d81a495ac86a816cb37044
while read -r hash name; do
  curl -fsSL --retry 3 "https://raw.githubusercontent.com/netty/netty/netty-4.2.22.Final/microbench/src/main/java/io/netty/microbench/util/$name.java" -o "$p/$name.java"
  git hash-object "$p/$name.java" > "$out/$name.hash"
  test "$(cat "$out/$name.hash")" = "$hash" || { echo "Source drift $name"; exit 1; }
done <<'HASH'
20f7b18b14844a567dec6c86ec46a6080731aa94 AbstractMicrobenchmark
ba45ddcc52cbaeed0f792a481f7050bf216402f1 AbstractMicrobenchmarkBase
98031e48abeacbad5a50ced5b29f21e780d3b7ca ResourceLeakDetectorRecordBenchmark
e10af5bf6148ee6e956eba80cfc24bd1b3997841 ResourceLeakDetectorBenchmark
HASH
javac --release 21 -cp "$p/original:$libs" -processorpath "$libs" -processor org.openjdk.jmh.generators.BenchmarkProcessor \
  -d "$p/bench" "$p"/AbstractMicrobenchmark*.java "$p"/ResourceLeakDetector*Benchmark.java kernel_lab/ax/*.java
spec=${1:?Usage: run.sh shared-4}
# Balanced AB/BA, same VM, independent JVM per score. Do not change order based on results.
for pair in {1..8}; do
  case $pair in
    1|4|6|7) arms="original refresh";;
    *) arms="refresh original";;
  esac
  for arm in $arms; do
    echo "$spec $pair $arm"
    java -cp "$p/$arm:$p/bench:$libs" io.netty.microbench.util.Run "$spec" "$out/$pair-$arm.json" > "$p/log" || { tail -60 "$p/log"; exit 1; }
    grep -E '^# Warmup Iteration|^Iteration +[0-9]+:' "$p/log" > "$out/$pair-$arm.txt"
    tail -7 "$p/log"
  done
done
