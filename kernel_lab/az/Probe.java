package lab;

import java.util.*;
import java.util.concurrent.Phaser;
import org.openjdk.jcstress.infra.results.III_Result;

public class Probe {
    static final int N=256;
    final Races.Writers[] states=new Races.Writers[N];
    final III_Result[] results=new III_Result[N];
    final boolean[] add=new boolean[N];
    final long[][] time=new long[2][N];
    final Phaser sync=new Phaser(3);
    final Throwable[] sink=new Throwable[2];

    void actor(int id, boolean clock) {
        while(sync.arriveAndAwaitAdvance()>=0) {
            for(int i=0;i<N;i++) {
                var s=states[i];
                var r=results[i];
                if(clock) time[id][i]=System.nanoTime();
                if(id==0) s.one(r); else s.two(r);
                if((id==0?r.r1:r.r2)==2 && add[i]) sink[id]=new Throwable();
            }
            sync.arriveAndAwaitAdvance();
        }
    }

    void run(boolean clock) {
        Random random=new Random(345);
        for(int id=0;id<2;id++) {
            int k=id;
            new Thread(()->actor(k,clock)).start();
        }
        for(int block=-1;block<6;block++) {
            int[][] gaps=new int[2][500*N];
            int[] n=new int[2], hits=new int[2];
            for(int j=0;j<500;j++) {
                for(int i=0;i<N;i++) {
                    states[i]=new Races.Writers();
                    results[i]=new III_Result();
                    add[i]=random.nextBoolean();
                }
                sync.arriveAndAwaitAdvance();
                sync.arriveAndAwaitAdvance();
                for(int i=0;i<N;i++) {
                    var r=results[i];
                    states[i].finish(r);
                    if(r.r3<=0 || r.r1+r.r2>3) throw new AssertionError();
                    if(i+1==N || r.r1+r.r2!=3) continue;
                    int g=add[i]?1:0;
                    gaps[g][n[g]++]=(int)Math.min(Integer.MAX_VALUE,Math.abs(time[0][i+1]-time[1][i+1]));
                    var next=results[i+1];
                    if(next.r1+next.r2==3) hits[g]++;
                }
            }
            if(block>=0) for(int g=0;g<2;g++) {
                Arrays.sort(gaps[g],0,n[g]);
                System.out.printf("%s,%d,%d,%d,%d,%d%n",clock,block,g,n[g],hits[g],gaps[g][n[g]/2]);
            }
        }
        sync.forceTermination();
    }

    public static void main(String[] args) {
        if(args.length>0) new Probe().run(Boolean.parseBoolean(args[0]));
        else for(int i=0;i<60000;i++) {
            var f=new Races.Fixture();
            if(i%4==0) f.force(); else f.t.record("x");
            if(!f.close()) throw new AssertionError();
        }
    }
}
