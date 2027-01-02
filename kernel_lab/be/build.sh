#!/bin/bash
lab=be
source kernel_lab/bb/setup.sh
for arm in original refresh drop; do
    src="$d/$arm/$path"
    mkdir -p "$(dirname "$src")"
    cp "$d/$path" "$src"
    if [[ $arm == refresh ]]; then
        tr -d '\r' < kernel_lab/av/refresh.patch | patch -F0 --batch -d "$d/$arm" -p1
        test "$(git hash-object "$src")" = 6c86936eb27142a8f6d81a495ac86a816cb37044
    elif [[ $arm == drop ]]; then
        tr -d '\r' < kernel_lab/be/drop.patch | patch -F0 --batch -d "$d/$arm" -p1
        grep -q 'if (!headUpdater.compareAndSet(this, oldHead, newHead))' "$src"
    fi
    git hash-object "$src" >> "$out/sources.txt"
    javac --release 8 -Xlint:-options -proc:none -cp "$cp" -d "$d/$arm" "$src"
done
