# 03-AW measurement plan

Primary endpoint is aggregate replies/s in windows 5–8 for one deliberately tracked shared unpooled response with four clients, four loops and 32 requests per batch. Twelve adjacent pairs of fresh JVMs with randomized balanced order, fixed before running. Use paired log ratios, two-sided exact randomization over all 924 balanced assignments at alpha .05, and a paired percentile bootstrap 95% interval. Use each pair once. No exclusions or optional stopping.

Secondary checks are exploratory. Compare earlier windows, JVM compilation and GC counts, G1 with larger young generation, a reduced CPU set, a CAS probe after each attempt, pooled shared and per-connection caches, an untracked shared cache, and 1,024 naturally sampled cache entries requested in runs of 128 per client. Report per-window batch p99 separately from throughput. Never pool the many replies into independent replicates.
