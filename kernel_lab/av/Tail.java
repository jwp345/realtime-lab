package lab;

import java.util.concurrent.ConcurrentLinkedQueue;

public final class Tail {
    static final int LAST=4096;
    static final ConcurrentLinkedQueue<long[][]> ALL=new ConcurrentLinkedQueue<>();
    static final ThreadLocal<long[][]> LOCAL=ThreadLocal.withInitial(()->{
        long[][] a=new long[2][LAST+3]; ALL.add(a); return a;
    });
    public static void done(Object hint,int failures) {
        if(!Replies.measuring) return;
        long[] a=LOCAL.get()[hint==null?0:1];
        a[Math.min(failures,LAST)]++;
        a[LAST+1]+=failures;
        a[LAST+2]=Math.max(a[LAST+2],failures);
    }
    public static void main(String[] args) throws Exception {
        Replies.main(args);
        for(int k=0;k<2;k++) {
            long[] sum=new long[LAST+2]; long max=0;
            for(long[][] a:ALL) {
                for(int i=0;i<sum.length;i++) sum[i]+=a[k][i];
                max=Math.max(max,a[k][LAST+2]);
            }
            long n=0,b8=0,b32=0,b128=0;
            for(int i=0;i<=LAST;i++) {
                n+=sum[i];
                if(i>=8)b8+=sum[i];
                if(i>=32)b32+=sum[i];
                if(i>=128)b128+=sum[i];
            }
            int p99=0;
            for(long m=sum[0];m*100<n*99;) m+=sum[++p99];
            System.out.printf("tail,%s,%s,%d,%d,%d,%d,%d,%d,%d,%d%n",args[5],args[6],k,n,sum[LAST+1],p99,max,b8,b32,b128);
        }
    }
}
