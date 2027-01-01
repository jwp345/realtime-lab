# Add leak detection levels to ResourceLeakDetector lifecycle benchmarks

## Motivation

ResourceLeakDetectorBenchmark.open() inherits DISABLED from AbstractMicrobenchmarkBase. The benchmark constructs a detector with a sampling interval of 128, but open() returns null before reaching the sampling decision under that setting. This is a useful disabled baseline. It doesn't show the cost of sampling or closing a tracker.

## Changes

Keep open() and its existing setup unchanged. Add a separate trackAndClose benchmark with DISABLED, SIMPLE and PARANOID parameters. The benchmark returns whether a tracker was created and successfully closed. Closing sampled trackers keeps them from accumulating against the static dummy object.

The level is process-wide. A benchmark-scoped JMH state saves it at trial setup and restores it at teardown. Only the new method depends on that state. The patch leaves the shared harness and runtime code unchanged.

## Verification


Compiled the upstream benchmark and the proposed version with the JMH 1.36 annotation processor, using the 4.2 benchmark sources at fa92b64 and netty-common 4.2.22.Final. Ran both on the same Ubuntu VM with JDK 21, Netty's custom executor, one thread, three forks, four 500 ms warmup iterations and six 500 ms measurement iterations per fork. Used the JMH GC profiler.

| Method | Level | Throughput (M ops/s) | Allocated (B/op) |
|---|---|---:|---:|
| Existing open | DISABLED | 1,519.8 | <0.001 |
| Unchanged open in the proposed version | DISABLED | 1,547.4 | <0.001 |
| trackAndClose | DISABLED | 1,532.0 | <0.001 |
| trackAndClose | SIMPLE | 47.51 | 12.13 |
| trackAndClose | PARANOID | 0.442 | 1,552.00 |

These are steady-state measurements of different execution paths. No speedup is claimed. The observed SIMPLE allocation per invocation is close to the PARANOID value divided by the configured sampling interval of 128.

A separate check called the proposed method 131,072 times per level. Successful closes were 0 for DISABLED, 998 for SIMPLE and 131,072 for PARANOID. Each trial restored the original level and open() returned null afterwards. The SIMPLE count varies across runs.

[Reproduction and raw JMH output](https://github.com/jwp345/realtime-lab/tree/main/results/03-AL) · [Ubuntu run](https://github.com/jwp345/realtime-lab/actions/runs/53118631819)
