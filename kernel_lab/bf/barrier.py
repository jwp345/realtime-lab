"""Randomize submission within each JVM. Netty stays untouched."""
from pathlib import Path
import sys

s=Path('kernel_lab/be/Leaks.java').read_text()
i=s.index('        var left=')
j=s.index('    }\n    static void produce',i)
s=s[:i]+'''        Callable<Integer> owner=()->{
            int index=start.await(5,TimeUnit.SECONDS);
            abandonDelivery(b,forced ? delayed : (Object)name);
            return index;
        };
        Callable<Integer> normal=()->{
            int index=start.await(5,TimeUnit.SECONDS);
            if(forced) await(entered);
            finishDelivery(b);
            released.countDown();
            return index;
        };
        boolean tracked=name.startsWith("OWNER-churn-");
        boolean ownerSubmittedFirst=!tracked || schedule.get(Integer.parseInt(name.substring(12)));
        Future<Integer> first=executor.submit(ownerSubmittedFirst?owner:normal);
        Future<Integer> second=executor.submit(ownerSubmittedFirst?normal:owner);
        int a=first.get(10,TimeUnit.SECONDS), bIndex=second.get(10,TimeUnit.SECONDS);
        if(a+bIndex!=1) throw new AssertionError();
        if(tracked) log.append(name.substring(12)).append(',').append(ownerSubmittedFirst?"O":"R")
            .append(',').append((ownerSubmittedFirst?a:bIndex)==0?"O":"R").append((char)10);
'''+s[j:]
s=s.replace('    static void produce','''    static final StringBuilder log=new StringBuilder();
    static final ArrayList<Boolean> schedule=new ArrayList<>();
    static {
        for(int i=0;i<2048;i++) schedule.add(i%2==0);
        java.util.Collections.shuffle(schedule,new java.util.Random(System.getProperty("seed").hashCode()));
    }
    static void produce''')
s=s.replace('for(int i=0;i<n;i++) produce(s,i);','if(s.equals("churn")) n=2048;\n                for(int i=0;i<n;i++) produce(s,i);')
s=s.replace('System.out.println(args[0]+" "+reports.size()+"/"+total);','System.out.print(log);')
Path(sys.argv[1]).write_text(s)
