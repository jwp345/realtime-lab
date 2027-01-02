package io.netty.microbench.util;

import java.util.concurrent.TimeUnit;
import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.profile.GCProfiler;
import org.openjdk.jmh.results.format.ResultFormatType;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.options.ChainedOptionsBuilder;
import org.openjdk.jmh.runner.options.OptionsBuilder;
import org.openjdk.jmh.runner.options.TimeValue;

public final class Run {
    public static void main(String[] args) throws Exception {
        String[] spec = args[0].split("-");
        String method = spec[0];
        AbstractMicrobenchmark bench = "open".equals(method) ? new ResourceLeakDetectorBenchmark()
                : method.startsWith("record") ? new ResourceLeakDetectorRecordBenchmark()
                : new ResourceLeakDetectorContentionBenchmark();
        boolean smoke = args.length > 2;
        TimeValue period = TimeValue.milliseconds(smoke ? 100 : 500);
        ChainedOptionsBuilder b = new OptionsBuilder()
                .include(".*[.]" + bench.getClass().getSimpleName() + "[.]" + method + "$")
                .jvmArgs(bench.jvmArgs()).jvmArgsAppend("-Dio.netty.leakDetection.targetRecords=4", "-XX:+UseG1GC")
                .threads(Integer.parseInt(spec[1])).forks(1)
                .warmupIterations(smoke ? 1 : 10).warmupTime(period)
                .measurementIterations(smoke ? 1 : 15).measurementTime(period)
                .addProfiler(GCProfiler.class).mode(Mode.Throughput).timeUnit(TimeUnit.SECONDS)
                .shouldFailOnError(true).resultFormat(ResultFormatType.JSON).result(args[1]);
        if (spec.length == 3) {
            b.param("recordTimes", spec[2]);
        }
        new Runner(b.build()).runSingle();
    }
}
