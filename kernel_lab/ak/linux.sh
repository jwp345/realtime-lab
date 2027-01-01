#!/bin/bash
set -euo pipefail
v=$1
p=bin/ak/$v
mkdir -p "$p"
for a in buffer common transport resolver; do
  f=netty-$a-$v.jar
  curl --fail --silent --show-error --retry 3 -o "$p/$f" "https://repo.maven.apache.org/maven2/io/netty/netty-$a/$v/$f"
done
grep -F -- "-$v.jar" kernel_lab/ak/jars.sha256 | tr -d '\r' | (cd "$p"; sha256sum -c -)
javac --release 21 -cp "$p/*" -d "$p" kernel_lab/ak/FirstSample.java
{
  uname -srm
  grep '^PRETTY_NAME=' /etc/os-release
  findmnt -n -o FSTYPE -T "$p"
  python3 -Bu kernel_lab/ak/run.py bin/ak "$v" 6 "bin/ak/ubuntu-$v.csv.gz"
} | tee "bin/ak/ubuntu-$v.txt"
