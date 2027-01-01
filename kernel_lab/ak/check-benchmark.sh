#!/bin/bash
set -euo pipefail
src=${1:?pass the Netty git checkout}
rev=fa92b64a93fadcf851931bacbdd0739fb5ead3db
p=bin/ak/bench
mkdir -p "$p"
for c in AbstractMicrobenchmarkBase AbstractMicrobenchmark ResourceLeakDetectorBenchmark; do
  git -C "$src" show "$rev:microbench/src/main/java/io/netty/microbench/util/$c.java" > "$p/$c.java"
done
for a in org/openjdk/jmh/jmh-core/1.36/jmh-core-1.36.jar \
         org/junit/platform/junit-platform-console-standalone/1.11.4/junit-platform-console-standalone-1.11.4.jar \
         io/netty/netty-common/4.2.22.Final/netty-common-4.2.22.Final.jar; do
  curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/$a" -o "$p/${a##*/}"
done
(cd "$p"; sha256sum -c - <<'HASH'
f90974e37d0da8886b5c05e6e3e7e20556900d747c5a41c1023b47c3301ea73c  jmh-core-1.36.jar
b016ef6b1c3454d6d7c2c88ce081dabf289699686af6622d6e4e2e1b54b4a2fc  junit-platform-console-standalone-1.11.4.jar
89899df1c280adbc22199d1c3434275a76de449ca168dd4bb6c7d4c81305bf93  netty-common-4.2.22.Final.jar
HASH
)
javac --release 21 -proc:none -cp "$p/*" -d "$p" "$p"/*.java kernel_lab/ak/BenchmarkCheck.java
java -cp "$p:$p/*" BenchmarkCheck
