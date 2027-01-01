#!/bin/bash
set -euo pipefail
export LC_ALL=C
p=$(mktemp -d)
out=bin/at/results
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
for arm in original split reuse; do
  dir="$p/$arm"
  mkdir -p "$dir/$(dirname "$path")"
  cp "$p/ResourceLeakDetector.java" "$dir/$path"
  if [[ $arm != original ]]; then
    tr -d '\r' < "kernel_lab/at/$arm.patch" | patch -F0 --batch -d "$dir" -p1
  fi
  git hash-object "$dir/$path" > "$out/$arm.hash"
  javac --release 8 -Xlint:-options -proc:none -cp "$libs" -d "$dir" "$dir/$path"
done
if [[ ${1:-all} != bench ]]; then
  javac --release 21 -proc:none -cp "$libs" -d "$p/check" kernel_lab/at/Sizes.java
  echo 'Premain-Class: lab.Sizes' > "$p/manifest"
  jar cfm "$p/sizes.jar" "$p/manifest" -C "$p/check" lab/Sizes.class
  for arm in original split reuse; do
    java -Xmx512m -javaagent:"$p/sizes.jar" -cp "$p/$arm:$p/sizes.jar:$libs" lab.Sizes "$arm"
  done > "$out/sizes.txt"
  testfile=ResourceLeakDetectorTest.java
  curl -fsSL --retry 3 "https://raw.githubusercontent.com/netty/netty/netty-4.2.22.Final/common/src/test/java/io/netty/util/$testfile" -o "$p/$testfile"
  test "$(git hash-object "$p/$testfile")" = 7d49279a6326abfed5661e4426246142e274fe2e
  javac --release 21 -proc:none -cp "$libs" -d "$p/check" "$p/$testfile" kernel_lab/at/Checks.java
  for arm in original split reuse; do
    cp="$p/$arm:$p/check:$libs"
    java -ea -Xmx512m -cp "$cp" org.junit.platform.console.ConsoleLauncher execute --disable-ansi-colors --disable-banner --details=summary --select-class io.netty.util.ResourceLeakDetectorTest | tee "$out/$arm-junit.txt"
    for mode in 4:true 4:false 1024:true 0:true; do
      java -ea -Xmx512m -Dio.netty.leakDetection.targetRecords="${mode%:*}" -Dio.netty.leakDetection.trackClose="${mode#*:}" -cp "$cp" lab.Checks "$arm" | tee "$out/$arm-${mode/:/-}.txt"
    done
  done
fi
if [[ ${1:-all} == checks ]]; then exit 0; fi
javac --release 21 -cp "$libs" -processorpath "$libs" -processor org.openjdk.jmh.generators.BenchmarkProcessor -d "$p/bench" kernel_lab/at/RecordBench.java
for fork in 1 2 3; do
  case $fork in
    1) arms="original split reuse";;
    2) arms="reuse original split";;
    3) arms="split reuse original";;
  esac
  for arm in $arms; do
    for spec in 1:shared 4:isolated 2:shared 4:shared 4:hinted 1:deep 4:deep 1:lifecycle; do
      name="$fork-$arm-${spec/:/-}"
      java -cp "$p/$arm:$p/bench:$libs" org.openjdk.jmh.Main "lab[.]RecordBench[.]${spec#*:}$" \
        -jvmArgs "-Xms512m -Xmx512m -XX:+UseG1GC -Dio.netty.leakDetection.level=paranoid -Dio.netty.leakDetection.targetRecords=4" \
        -f 1 -t "${spec%:*}" -wi 4 -w 300ms -i 6 -r 300ms -prof gc -bm thrpt -tu s -foe true \
        -rf json -rff "$out/$name.json" > "$p/log" || { tail -70 "$p/log"; exit 1; }
      echo "$name"; tail -6 "$p/log"
    done
  done
done
