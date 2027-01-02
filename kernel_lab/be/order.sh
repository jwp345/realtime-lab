#!/bin/bash
source kernel_lab/be/build.sh
# Keep the same leak handler, allocation site and drain protocol as the first run.
case $1 in
    early) tasks='abandonDelivery(b,owner); finishDelivery(b);';;
    late) tasks='finishDelivery(b); abandonDelivery(b,owner);';;
    retry) tasks='race(b,owner,true);';;
    *) exit 1;;
esac
sed -e "/if(scenario.equals(\"serial\")) {/,/^        }$/c\\        $tasks" \
    -e 's/new String\[\]{"serial","forced","race","churn"}/new String[]{"churn"}/' \
    -e 's/?512:64;/?2048:64;/' kernel_lab/be/Leaks.java > "$d/Leaks.java"
grep -F "$tasks" "$d/Leaks.java"
javac -proc:none -cp "$cp" -d "$d/classes" "$d/Leaks.java"
cd "$out"
for arm in original refresh drop; do
    java -Xms128m -Xmx256m -Dio.netty.leakDetection.level=paranoid -Dio.netty.leakDetection.targetRecords=4 \
        -cp "$d/$arm:$cp" lab.Leaks "$arm-order" quality
done
