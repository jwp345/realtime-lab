package io.netty.microbench.util;

import io.netty.util.ResourceLeakDetector;

public final class Check {
    public static void main(String[] args) {
        ResourceLeakDetectorBenchmark b = new ResourceLeakDetectorBenchmark();
        b.setup();
        if (ResourceLeakDetector.getLevel() != ResourceLeakDetector.Level.DISABLED) throw new AssertionError();
        int n = 131072;
        for (String name : new String[]{"DISABLED","SIMPLE","PARANOID"}) {
            ResourceLeakDetectorBenchmark.Detection state = new ResourceLeakDetectorBenchmark.Detection();
            state.level = ResourceLeakDetector.Level.valueOf(name);
            int hits = 0;
            state.enable();
            try {
                for (int i = 0; i < n; ++i) if (b.trackAndClose(state)) ++hits;
            } finally {
                state.restore();
            }
            if (ResourceLeakDetector.getLevel() != ResourceLeakDetector.Level.DISABLED || b.open() != null)
                throw new AssertionError("global state");
            if (name.equals("DISABLED") ? hits != 0 : name.equals("PARANOID") ? hits != n : hits == 0 || hits == n)
                throw new AssertionError(name);
            System.out.println(name + " closed=" + hits + "/" + n + " restored=" + ResourceLeakDetector.getLevel());
        }
    }
}
