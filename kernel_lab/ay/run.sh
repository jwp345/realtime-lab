#!/bin/bash
set -euo pipefail
export LC_ALL=C
arm=${1:?original or refresh}
arch=${2:?X64 or ARM64}
d=$(mktemp -d)
out=$PWD/bin/ay/results
mkdir -p "$out" "$d/lib"
{ uname -srm; java -version 2>&1; nproc; lscpu | grep -E '^Architecture:|^Model name:|^Vendor ID:'; java -XshowSettings:properties -version 2>&1 | grep 'os.arch ='; } > "$out/env.txt"
case "$arch-$(uname -m)" in
 X64-x86_64) grep -q 'os.arch = amd64' "$out/env.txt";;
 ARM64-aarch64) grep -q 'os.arch = aarch64' "$out/env.txt";;
 *) exit 1;;
esac
for path in org/openjdk/jcstress/jcstress-core/0.16/jcstress-core-0.16.jar net/sf/jopt-simple/jopt-simple/4.6/jopt-simple-4.6.jar net/java/dev/jna/jna/5.8.0/jna-5.8.0.jar net/java/dev/jna/jna-platform/5.8.0/jna-platform-5.8.0.jar org/jetbrains/annotations/26.0.2/annotations-26.0.2.jar io/netty/netty-common/4.2.22.Final/netty-common-4.2.22.Final.jar; do
  curl -fsSL --retry 6 "https://repo.maven.apache.org/maven2/$path" -o "$d/lib/${path##*/}"
done
(cd "$d/lib"; sha256sum -c - <<'HASH'
58ee119c227bd02a86ad47f32b6165537e42502ef6cc8140d6454b0cac29f6ac  jcstress-core-0.16.jar
930273cc1c492f25661ea62413a6da3fd7f6e01bf1c4dcc0817fc8696a7b07ac  jna-5.8.0.jar
ffd93fe1bc07de6f33eabf3d051c3636e01a01c17cb0da8448c53a2ac5e3bf7a  jna-platform-5.8.0.jar
3fcfbe3203c2ea521bf7640484fd35d6303186ea2e08e72f032d640ca067ffda  jopt-simple-4.6.jar
2037be378980d3ba9333e97955f3b2cde392aa124d04ca73ce2eee6657199297  annotations-26.0.2.jar
89899df1c280adbc22199d1c3434275a76de449ca168dd4bb6c7d4c81305bf93  netty-common-4.2.22.Final.jar
HASH
)
path=common/src/main/java/io/netty/util/ResourceLeakDetector.java
mkdir -p "$d/$(dirname "$path")"
curl -fsSL --retry 6 "https://raw.githubusercontent.com/netty/netty/netty-4.2.22.Final/$path" -o "$d/$path"
test "$(git hash-object "$d/$path")" = 0705d4cb057c4998c9062b35a8b3e2193a486a6f
if [[ $arm == refresh ]]; then
    tr -d '\r' < kernel_lab/av/refresh.patch | patch -F0 --batch -d "$d" -p1
    test "$(git hash-object "$d/$path")" = 6c86936eb27142a8f6d81a495ac86a816cb37044
else
    test "$arm" = original
fi
git hash-object "$d/$path" > "$out/source.hash"
javac --release 8 -Xlint:-options -proc:none -cp "$d/lib/*" -d "$d/classes" "$d/$path"
cp="$d/classes:$d/lib/*"
javac -cp "$cp" -processor org.openjdk.jcstress.infra.processors.JCStressTestProcessor -d "$d/classes" kernel_lab/ay/Races.java
cd "$d"
affinity=NONE
selection='lab.*'
expected=7
# NONE requires three distinct cores. Use LOCAL for SMT on x64.
if [[ $arch == X64 ]]; then affinity=LOCAL; fi
if [[ ${3:-all} == supplement ]]; then
    affinity=LOCAL
    selection='.*(Plain|Close)'
    expected=2
fi
run() {
    local name=$1 test=$2 flags=$3 forks=$4 iters=$5 ms=$6
    java -cp "$cp" org.openjdk.jcstress.Main -m quick -af "$affinity" -sc false -c 4 -v \
        -t "$test" -f "$forks" -iters "$iters" -time "$ms" -r "$d/report-$name" \
        -jvmArgs "-Xmx256m $flags" > "$out/$name.txt" 2>&1
}
for mode in tiered c2 int off; do
    case $mode in
      tiered) args=('lab.*' '-Dio.netty.leakDetection.trackClose=true' 2 5 300);;
      c2) args=('lab.*' '-XX:-TieredCompilation -Dio.netty.leakDetection.trackClose=true' 2 5 300);;
      int) args=('lab.*' '-Xint -Dio.netty.leakDetection.trackClose=true' 1 3 200);;
      off) args=('.*Close' '-Dio.netty.leakDetection.trackClose=false' 2 5 300);;
    esac
    if [[ $mode != off ]]; then args[0]=$selection; fi
    run "$mode" "${args[@]}" || { tail -60 "$out/$mode.txt"; exit 1; }
    count=$expected
    if [[ $mode == off ]]; then count=1; fi
    test "$(sed -n '/RUN RESULTS:/,$p' "$out/$mode.txt" | grep -c '\[OK\] lab.Races.')" = "$count"
    grep 'planned;' "$out/$mode.txt" | tail -1
done
if [[ $arm == refresh ]]; then
    affinity=NONE
    # Retain the stale first callback result on retry, in a separate class directory.
    sed 's/if (hint != null) {/if (false) {/' "$path" > "$d/ResourceLeakDetector.java"
    javac --release 8 -Xlint:-options -proc:none -cp "$d/lib/*" -d "$d/mutant" "$d/ResourceLeakDetector.java"
    cp="$d/mutant:$cp"
    if run mutant '.*Retry' '-Dio.netty.leakDetection.trackClose=true' 1 2 100; then exit 1; fi
    grep -q 'Forbidden' "$out/mutant.txt"
    grep -q '1 failed, 0 soft errs, 0 hard errs' "$out/mutant.txt"
fi
