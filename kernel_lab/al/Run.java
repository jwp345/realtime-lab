package io.netty.microbench.util;

import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.profile.GCProfiler;
import org.openjdk.jmh.results.format.ResultFormatType;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.options.ChainedOptionsBuilder;
import org.openjdk.jmh.runner.options.TimeValue;
import java.util.concurrent.TimeUnit;

public final class Run {
    public static void main(String[] args) throws Exception {
        ResourceLeakDetectorBenchmark bench = new ResourceLeakDetectorBenchmark();
        ChainedOptionsBuilder options = bench.newOptionsBuilder()
                .mode(Mode.Throughput).timeUnit(TimeUnit.SECONDS)
                .threads(1).forks(Integer.parseInt(args[1]))
                .warmupIterations(4).warmupTime(TimeValue.milliseconds(500))
                .measurementIterations(6).measurementTime(TimeValue.milliseconds(500))
                .addProfiler(GCProfiler.class).shouldFailOnError(true)
                .resultFormat(ResultFormatType.JSON).result(args[0]);
        if (args.length == 3) {
            options.exclude(".*[.]open$").jvmArgsAppend("-Dio.netty.leakDetection.trackClose=" + args[2]);
        }
        new Runner(options.build()).run();
    }
}
