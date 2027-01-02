#!/bin/bash
lab=bd
source kernel_lab/bb/setup.sh
tool=$1
sed 's/new NioEventLoopGroup(4)/new NioEventLoopGroup(Integer.getInteger("loops"))/;s/new long\[5\]/new long[1+Integer.getInteger("loops")]/;
    /\/\/ measurement end/a\                if(phase==1) { Files.createFile(Path.of("finished")); for(int j=0;j<3000 \&\& !Files.exists(Path.of("stop"));j++) Thread.sleep(10); }
' kernel_lab/bb/Arena.java > "$d/Arena.java"
javac -proc:none -cp "$cp" -d "$d/classes" "$d/Arena.java" kernel_lab/bd/Inspect.java
cp kernel_lab/bd/stack.py "$d/"
cd "$d"
if [[ $tool == async ]]; then
    curl -fsSL --retry 4 https://github.com/async-profiler/async-profiler/releases/download/v4.2/async-profiler-4.2-linux-x64.tar.gz -o ap.tgz
    echo '1d8faf6cfcbf63efdbdbc1d324f1822515987c455ac377fcfcd53b5ce6243d2b  ap.tgz' | sha256sum -c -
    tar xzf ap.tgz
    ap="$d/async-profiler-4.2-linux-x64/bin/asprof"
fi
gate() {
    for i in {1..1800}; do
        if [[ -f $1 ]]; then return; fi
        if ! kill -0 "$pid"; then wait "$pid"; exit 1; fi
        sleep .05
    done
    exit 1
}
for rep in 1 2 3; do
    case $rep in
        1) order="miss4 hit1 hit4";;
        2) order="hit1 hit4 miss4";;
        3) order="hit4 miss4 hit1";;
    esac
    for cfg in $order; do
        id=$rep-$cfg
        mkdir "$d/$id"
        cd "$d/$id"
        java "${java_opts[@]}" -Dwarm=512 -Dloops="${cfg: -1}" -Dgate=true -Dio.netty.leakDetection.level=advanced \
            -cp "$cp" lab.Arena 100 2048 1 "${cfg%?}" unpooled "$id" stock >> "$out/data.csv" &
        pid=$!
        gate ready
        case $tool in
            jfr) jcmd "$pid" JFR.start name=arena settings=profile 'jdk.ExecutionSample#period=2ms';;
            async) "$ap" start -e itimer -i 1ms "$pid";;
        esac
        touch go
        gate finished
        case $tool in
            jfr) jcmd "$pid" JFR.stop name=arena filename="$PWD/run.jfr";;
            async) "$ap" stop -o collapsed -f "$PWD/cpu.txt" "$pid";;
        esac
        touch stop
        wait "$pid"
        if [[ $tool == jfr ]]; then java -cp "$cp" Inspect run.jfr > cpu.txt; fi
        if [[ $tool != plain ]]; then
            python3 "$d/stack.py" "$id" "$tool" >> "$out/stacks.csv"
            if [[ $id == 1-hit4 ]]; then
                for sample in example-*.txt; do
                    if [[ -f $sample ]]; then cp "$sample" "$out/"; fi
                done
            fi
        fi
        tail -1 "$out/data.csv"
    done
done
