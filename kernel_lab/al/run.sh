#!/bin/bash
set -euo pipefail
export LC_ALL=C
rev=fa92b64a93fadcf851931bacbdd0739fb5ead3db
src=microbench/src/main/java/io/netty/microbench/util
p=$(mktemp -d)
out=bin/al/results
mkdir -p "$out" "$p/lib" "$p/original/$src" "$p/candidate/$src"
for c in AbstractMicrobenchmarkBase AbstractMicrobenchmark ResourceLeakDetectorBenchmark; do
  curl -fsSL --retry 3 "https://raw.githubusercontent.com/netty/netty/$rev/$src/$c.java" -o "$p/original/$src/$c.java"
  cp "$p/original/$src/$c.java" "$p/candidate/$src/"
done
test "$(git hash-object "$p/original/$src/AbstractMicrobenchmark.java")" = 20f7b18b14844a567dec6c86ec46a6080731aa94
test "$(git hash-object "$p/original/$src/AbstractMicrobenchmarkBase.java")" = ba45ddcc52cbaeed0f792a481f7050bf216402f1
test "$(git hash-object "$p/original/$src/ResourceLeakDetectorBenchmark.java")" = e10af5bf6148ee6e956eba80cfc24bd1b3997841
tr -d '\r' < kernel_lab/al/netty.patch | patch --batch -F0 -d "$p/candidate" -p1
for a in org/openjdk/jmh/jmh-core/1.36/jmh-core-1.36.jar \
         org/openjdk/jmh/jmh-generator-annprocess/1.36/jmh-generator-annprocess-1.36.jar \
         org/apache/commons/commons-math3/3.6.1/commons-math3-3.6.1.jar \
         net/sf/jopt-simple/jopt-simple/5.0.4/jopt-simple-5.0.4.jar \
         org/junit/platform/junit-platform-console-standalone/1.11.4/junit-platform-console-standalone-1.11.4.jar \
         io/netty/netty-common/4.2.22.Final/netty-common-4.2.22.Final.jar; do
  curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/$a" -o "$p/lib/${a##*/}"
done
(cd "$p/lib"; sha256sum -c - <<'HASH'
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
for arm in original candidate; do
  javac --release 21 -cp "$libs" -processorpath "$libs" -processor org.openjdk.jmh.generators.BenchmarkProcessor \
    -d "$p/$arm" "$p/$arm/$src/"*.java kernel_lab/al/Run.java
done
javac --release 21 -proc:none -cp "$p/candidate:$libs" -d "$p/candidate" kernel_lab/al/Check.java
{
  uname -srm
  grep '^PRETTY_NAME=' /etc/os-release
  java -version 2>&1
  java -cp "$p/candidate:$libs" io.netty.microbench.util.Check
} | tee "$out/check.txt"
if [[ ${1:-main} == prepare-am ]]; then
  return 0
elif [[ ${1:-main} == control ]]; then
  for flag in true false; do
    java -cp "$p/candidate:$libs" io.netty.microbench.util.Run "$out/close-$flag.json" 3 "$flag"
  done
else
  for arm in original candidate; do
    java -cp "$p/$arm:$libs" io.netty.microbench.util.Run "$out/$arm.json" 3
  done
fi
