#!/bin/bash
set -euo pipefail
export LC_ALL=C

arch=X64
d=$(mktemp -d)
out=$PWD/bin/$lab/results
mkdir -p "$out" "$d/lib"
{ uname -srm; java -version 2>&1; nproc; lscpu | grep -E '^Architecture:|^Model name:|^Vendor ID:'; java -XshowSettings:properties -version 2>&1 | grep 'os.arch ='; } > "$out/env.txt"
case "$arch-$(uname -m)" in
 X64-x86_64) grep -q 'os.arch = amd64' "$out/env.txt";;
 ARM64-aarch64) grep -q 'os.arch = aarch64' "$out/env.txt";;
 *) exit 1;;
esac
for path in io/netty/netty-buffer/4.2.22.Final/netty-buffer-4.2.22.Final.jar io/netty/netty-resolver/4.2.22.Final/netty-resolver-4.2.22.Final.jar io/netty/netty-transport/4.2.22.Final/netty-transport-4.2.22.Final.jar org/jetbrains/annotations/26.0.2/annotations-26.0.2.jar io/netty/netty-common/4.2.22.Final/netty-common-4.2.22.Final.jar; do
  curl -fsSL --retry 6 "https://repo.maven.apache.org/maven2/$path" -o "$d/lib/${path##*/}"
done
(cd "$d/lib"; sha256sum -c - <<'HASH'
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


mkdir -p "$d/classes"
ulimit -Sn 8192
java_opts=(-Xms512m -Xmx512m -Dio.netty.leakDetection.samplingInterval=128 -Dio.netty.leakDetection.targetRecords=4)
