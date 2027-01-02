#!/bin/bash
set -euo pipefail
export LC_ALL=C

arch=${1:?X64 or ARM64}
d=$(mktemp -d)
out=$PWD/bin/ba/results
mkdir -p "$out" "$d/lib"
{ uname -srm; java -version 2>&1; nproc; lscpu | grep -E '^Architecture:|^Model name:|^Vendor ID:'; java -XshowSettings:properties -version 2>&1 | grep 'os.arch ='; } > "$out/env.txt"
case "$arch-$(uname -m)" in
 X64-x86_64) grep -q 'os.arch = amd64' "$out/env.txt";;
 ARM64-aarch64) grep -q 'os.arch = aarch64' "$out/env.txt";;
 *) exit 1;;
esac
for path in io/netty/netty-buffer/4.2.22.Final/netty-buffer-4.2.22.Final.jar io/netty/netty-resolver/4.2.22.Final/netty-resolver-4.2.22.Final.jar io/netty/netty-transport/4.2.22.Final/netty-transport-4.2.22.Final.jar org/openjdk/jcstress/jcstress-core/0.16/jcstress-core-0.16.jar net/sf/jopt-simple/jopt-simple/4.6/jopt-simple-4.6.jar net/java/dev/jna/jna/5.8.0/jna-5.8.0.jar net/java/dev/jna/jna-platform/5.8.0/jna-platform-5.8.0.jar org/jetbrains/annotations/26.0.2/annotations-26.0.2.jar io/netty/netty-common/4.2.22.Final/netty-common-4.2.22.Final.jar; do
  curl -fsSL --retry 6 "https://repo.maven.apache.org/maven2/$path" -o "$d/lib/${path##*/}"
done
(cd "$d/lib"; sha256sum -c - <<'HASH'
58ee119c227bd02a86ad47f32b6165537e42502ef6cc8140d6454b0cac29f6ac  jcstress-core-0.16.jar
930273cc1c492f25661ea62413a6da3fd7f6e01bf1c4dcc0817fc8696a7b07ac  jna-5.8.0.jar
ffd93fe1bc07de6f33eabf3d051c3636e01a01c17cb0da8448c53a2ac5e3bf7a  jna-platform-5.8.0.jar
3fcfbe3203c2ea521bf7640484fd35d6303186ea2e08e72f032d640ca067ffda  jopt-simple-4.6.jar
2037be378980d3ba9333e97955f3b2cde392aa124d04ca73ce2eee6657199297  annotations-26.0.2.jar
89899df1c280adbc22199d1c3434275a76de449ca168dd4bb6c7d4c81305bf93  netty-common-4.2.22.Final.jar
b87a94d774976f7e72bc4b4487343b5cdef992ff92364407e5559466414e2777  netty-buffer-4.2.22.Final.jar
669ac9e6f4ffbad845f43fdf91a9a0bfde7ae25b38c937de689d6f15b0f089c6  netty-resolver-4.2.22.Final.jar
984bbce43cc44c5af00d74b67352d8876900460d7b9c1dde3e95325d0e57af44  netty-transport-4.2.22.Final.jar
HASH
)
path=common/src/main/java/io/netty/util/ResourceLeakDetector.java
mkdir -p "$d/$(dirname "$path")"
curl -fsSL --retry 6 "https://raw.githubusercontent.com/netty/netty/netty-4.2.22.Final/$path" -o "$d/$path"
test "$(git hash-object "$d/$path")" = 0705d4cb057c4998c9062b35a8b3e2193a486a6f

cp="$d/classes:$d/lib/*"

sed '/var ids=/i\        Progress.select(roots);
     /measuring=phase==1;/i\                Progress.active=phase==1;
     /measuring=false;/i\                Progress.active=false;
     /if(phase==0) continue;/a\                Progress.report(args, elapsed);' kernel_lab/av/Replies.java > "$d/Replies.java"
javac -proc:none -cp "$cp" -d "$d/classes" "$d/Replies.java" kernel_lab/ba/Progress.java
for arm in original refresh; do
    src="$d/$arm/$path"
    mkdir -p "$(dirname "$src")"
    cp "$d/$path" "$src"
    if [[ $arm == refresh ]]; then
        tr -d '\r' < kernel_lab/av/refresh.patch | patch -F0 --batch -d "$d/$arm" -p1
        test "$(git hash-object "$src")" = 6c86936eb27142a8f6d81a495ac86a816cb37044
    fi
    javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/$arm-stock" "$src"
    for mode in count timed; do
        start=0
        if [[ $mode == timed ]]; then start='System.nanoTime()'; fi
        sed "/TraceRecord newHead[ ;]/a\\                long begin = $start; int failures = -1;
        /} while (!headUpdater.compareAndSet(this, oldHead, newHead));/i\\                    failures++;
        /} while (!headUpdater.compareAndSet(this, oldHead, newHead));/a\\                lab.Progress.done(this, hint, failures, begin, $start);" "$src" > "$d/ResourceLeakDetector.java"
        grep -q lab.Progress.done "$d/ResourceLeakDetector.java"
        javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/$arm-$mode" "$d/ResourceLeakDetector.java"
    done
done
cd "$out"
for fork in 1 2 3 4; do
    arms="original refresh"
    if [[ $fork == 2 || $fork == 3 ]]; then arms="refresh original"; fi
    for cfg in stock-shared count-shared timed-shared timed-local; do
        for arm in $arms; do
            mode=$(echo "$cfg" | cut -d- -f1)
            kind=$(echo "$cfg" | cut -d- -f2)
            java -cp "$d/$arm-$mode:$cp" -Xms512m -Xmx512m -Dmode="$mode" \
                -Dio.netty.leakDetection.level=advanced -Dio.netty.leakDetection.samplingInterval=128 \
                -Dio.netty.leakDetection.targetRecords=4 lab.Replies 4 unpooled "$kind" 32 32768 "$fork" "$arm-$mode" | tee -a tcp.csv
        done
    done
done
