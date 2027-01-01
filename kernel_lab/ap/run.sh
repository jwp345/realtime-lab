#!/bin/bash
set -euo pipefail
export LC_ALL=C
d=$(mktemp -d)
out=bin/ap/results
mkdir -p "$out" "$d/lib"
while read -r hash file; do
  a=${file%-4.2.22.Final*}
  curl -fsSL --retry 3 "https://repo.maven.apache.org/maven2/io/netty/$a/4.2.22.Final/$file" -o "$d/lib/$file"
  echo "$hash  $d/lib/$file" | sha256sum -c -
done < kernel_lab/an/sha256
exported=java.base/jdk.internal.org.objectweb.asm=ALL-UNNAMED
sed -e '/Object r=head.get(t);/a\        Observe.access(t,r);' \
    -e '/s.tracker=t; s.track=cost;/a\        try { Observe.open(t); } catch(Exception e) { throw new AssertionError(e); }' \
    -e '/base=bytes();/i\                    Observe.measuring=true;' \
    -e '/if(mode.startsWith("order")) {/i\        if(mode.equals("retain")) { Observe.init(); run(false,32); Observe.print(); return; }' \
    kernel_lab/an/Echo.java > "$d/Echo.java"
sed '/super.visitCode();/a\                        if (hook.equals("close")) { mv.visitVarInsn(ALOAD,0); mv.visitMethodInsn(INVOKESTATIC,"an/Observe","finish","(Ljava/lang/Object;)V",false); }' kernel_lab/an/Patch.java > "$d/Patch.java"
javac --add-exports "$exported" -cp "$d/lib/*" -d "$d/base" "$d/Patch.java" "$d/Echo.java" kernel_lab/ap/*.java
java --add-exports "$exported" -cp "$d/base:$d/lib/*" an.Patch "$d/alloc" "$d/probe" "$d/lifecycle"
{ uname -srm; java -version 2>&1; } > "$out/env.txt"
for fork in 1 2; do
  for target in 0 1 4 8 64; do
    java -Xms768m -Xmx768m -Dio.netty.leakDetection.targetRecords="$target" --add-opens=java.base/java.lang=ALL-UNNAMED -cp "$d/probe:$d/alloc:$d/base:$d/lib/*" an.Echo retain > "$out/$fork-$target.csv"
    grep '^balance' "$out/$fork-$target.csv"
  done
done
