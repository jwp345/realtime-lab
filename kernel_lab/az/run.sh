#!/bin/bash
set -euo pipefail
export LC_ALL=C
group=${1:?group}
arch=${2:?X64 or ARM64}
d=$(mktemp -d)
out=$PWD/bin/az/results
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
cp kernel_lab/ay/Races.java "$d/Races.java"
if [[ $group == restore* ]]; then
    sed -i '/public static class Writers {/a\        static final boolean RESTORE=Boolean.getBoolean("restore"); static final ThreadLocal<Throwable> sink=new ThreadLocal<>();
    /r.r1=a;/a\            if(a==2 && RESTORE) sink.set(new Throwable());
    /r.r2=b;/a\            if(b==2 && RESTORE) sink.set(new Throwable());' "$d/Races.java"
fi
javac -cp "$cp" -processor org.openjdk.jcstress.infra.processors.JCStressTestProcessor -d "$d/classes" "$d/Races.java"
sed '/public static boolean cas/i\
    public static void done(int retries) { if(measuring) { long[] a=LOCAL.get(); a[0]++; if(retries>0)a[1]++; a[2]+=retries; if(retries>=8)a[3]++; } }' kernel_lab/av/Replies.java > "$d/Replies.java"
if [[ $group == tcpCost ]]; then
    sed -i '/public static void done/i\    static final boolean ADD=Boolean.getBoolean("restore"); static final ThreadLocal<Throwable> sink=new ThreadLocal<>();
    s/void done(int retries) {/void done(int retries) { if(ADD \&\& retries>0) sink.set(new Throwable());/' "$d/Replies.java"
fi
javac -proc:none -cp "$cp" -d "$d/classes" "$d/Replies.java" kernel_lab/az/Probe.java
for arm in original mutable refresh; do
    src="$d/$arm/$path"
    mkdir -p "$(dirname "$src")"
    cp "$d/$path" "$src"
    if [[ $arm == mutable ]]; then
        sed -i '686,688s/private final/private/' "$src"
        test "$(diff "$d/$path" "$src" | grep -c '^>')" = 3
    elif [[ $arm == refresh ]]; then
        tr -d '\r' < kernel_lab/av/refresh.patch | patch -F0 --batch -d "$d/$arm" -p1
        test "$(git hash-object "$src")" = 6c86936eb27142a8f6d81a495ac86a816cb37044
    fi
    if [[ $group == tcp* ]]; then
        sed -i '/TraceRecord newHead[ ;]/a\                int retries = -1;
        /} while (!headUpdater.compareAndSet(this, oldHead, newHead));/i\                    retries++;
        /} while (!headUpdater.compareAndSet(this, oldHead, newHead));/a\                lab.Replies.done(retries);' "$src"
        grep -q lab.Replies.done "$src"
    fi
    javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/$arm" "$src"
done
cd "$d"
aff=LOCAL
stride=256
count=40
opts=''
case $group in
 single|restore1) stride=1; count=10240;;
 c1) opts=-XX:TieredStopAtLevel=1;;
 c2) opts=-XX:-TieredCompilation;;
 asm)
    for arm in original refresh; do
      for tier in c1 c2; do
        opts=-XX:TieredStopAtLevel=1
        if [[ $tier == c2 ]]; then opts=-XX:-TieredCompilation; fi
        java -cp "$d/$arm:$cp" -Xbatch "$opts" -XX:CompileThreshold=1000 \
          '-XX:CompileCommand=dontinline,io.netty.util.ResourceLeakDetector$DefaultResourceLeak::record0' \
          '-XX:CompileCommand=print,io.netty.util.ResourceLeakDetector$DefaultResourceLeak::record0' \
          lab.Probe > "$out/$arm-$tier.txt"
        grep 'Compiled method' "$out/$arm-$tier.txt"
      done
      javap -p -c -cp "$d/$arm:$cp" 'io.netty.util.ResourceLeakDetector$DefaultResourceLeak' > "$out/$arm.bytecode"
      for timer in false true; do
        java -cp "$d/$arm:$cp" -Xmx512m lab.Probe "$timer" >> "$out/$arm.csv"
      done
    done
    exit 0;;
esac
for fork in 1 2 3; do
    case $fork in
      1) arms='original mutable refresh';;
      2) arms='mutable refresh original';;
      3) arms='refresh original mutable';;
    esac
    if [[ $group == restore* || $group == tcpCost ]]; then
        arms='refresh addback'
        if [[ $fork == 2 ]]; then arms='addback refresh'; fi
    fi
    for arm in $arms; do
        if [[ $group == tcpCost ]]; then
            restore=false
            if [[ $arm == addback ]]; then restore=true; fi
            java -cp "$d/refresh:$cp" -Drestore="$restore" -Xms512m -Xmx512m -Dio.netty.leakDetection.level=advanced \
                -Dio.netty.leakDetection.samplingInterval=128 -Dio.netty.leakDetection.targetRecords=4 \
                lab.Replies 4 unpooled shared 32 32768 "$fork" "$arm" | tee -a "$out/tcp.csv"
        elif [[ $group == tcp ]]; then
            for cfg in '4 unpooled shared 32' '4 unpooled shared 1' '4 pooled shared 32' '4 unpooled local 32'; do
                n=32768
                if [[ $cfg == *' 1' ]]; then n=8192; fi
                java -cp "$d/$arm:$cp" -Xms512m -Xmx512m -Dio.netty.leakDetection.level=advanced \
                    -Dio.netty.leakDetection.samplingInterval=128 -Dio.netty.leakDetection.targetRecords=4 \
                    lab.Replies $cfg "$n" "$fork" "$arm" | tee -a "$out/tcp.csv"
            done
        else
            log="$out/$fork-$arm.txt"
            if [[ $arm == addback ]]; then
                arm=refresh
                opts=-Drestore=true
            elif [[ $group == restore* ]]; then
                opts=-Drestore=false
            fi
            java -cp "$d/$arm:$cp" org.openjdk.jcstress.Main -m quick -af "$aff" -sc false -c 4 -v \
              -t '.*Writers' -f 1 -iters 5 -time 300 -strideSize "$stride" -strideCount "$count" -r "$d/report" \
              -jvmArgs "-Xmx256m -Dio.netty.leakDetection.trackClose=true $opts" > "$log" 2>&1 || { tail -30 "$log"; exit 1; }
            grep -E 'stride|planned|Acceptable' "$log" | tail -10
        fi
    done
done
