package an;

import java.lang.reflect.Field;

public final class Observe {
    static Field next,pos,drops;
    static final Object[] last=new Object[2], first=new Object[2];
    static final int[] calls=new int[2];
    static final int[][] hist=new int[2][100];
    static final long[][] attempts=new long[2][100], grow=new long[2][100];
    static final long[] total=new long[2], dropped=new long[2], retained=new long[2], created=new long[2];
    static boolean measuring;
    static int target;
    static Field field(Class<?> c,String name) throws Exception {
        Field f=c.getDeclaredField(name);
        f.setAccessible(true);
        return f;
    }
    static void init() throws Exception {
        Class<?> c=Class.forName("io.netty.util.ResourceLeakDetector$TraceRecord");
        next=field(c,"next");
        pos=field(c,"pos");
        drops=field(Echo.head.getDeclaringClass(),"droppedRecords");
        target=Integer.getInteger("io.netty.leakDetection.targetRecords",4);
    }
    static int index(Object t) {
        return t==Echo.slots[0].tracker?0:t==Echo.slots[1].tracker?1:-1;
    }
    static void open(Object t) throws Exception {
        int i=index(t);
        first[i]=last[i]=Echo.head.get(t);
        calls[i]=0;
    }
    static void access(Object t,Object r) throws Exception {
        int i=index(t);
        if(i<0) return;
        Object old=last[i];
        if (r==old) throw new AssertionError("head unchanged");
        int n=pos.getInt(old)+1;
        boolean add=next.get(r)==old;
        if(!add && next.get(r)!=next.get(old)) throw new AssertionError("unexpected link");
        if(measuring) {
            attempts[i][n]++;
            if(add) grow[i][n]++;
        }
        last[i]=r;
        calls[i]++;
    }
    // Invoked before the original closeBegin byte counter and before head is replaced.
    public static void finish(Object t) throws Exception {
        if(!measuring || Thread.currentThread()!=Echo.worker) return;
        int i=index(t);
        if(i<0) return;
        Object r=Echo.head.get(t);
        if (last[i]!=r) throw new AssertionError("latest");
        int len=0;
        while(pos.getInt(r)>=0) {
            if(pos.getInt(r)==0 && r!=first[i]) throw new AssertionError("initial");
            r=next.get(r);
            len++;
        }
        int lost=drops.getInt(t);
        if(calls[i]+1!=len+lost) throw new AssertionError("balance");
        total[i]++;
        created[i]+=calls[i];
        retained[i]+=len-1;
        dropped[i]+=lost;
        hist[i][len]++;
        first[i]=last[i]=null;
    }
    static void print() {
        for(int i=0;i<2;i++) {
            System.out.printf("balance,%d,%d,%d,%d,%d,%d%n",target,i,total[i],created[i],retained[i],dropped[i]);
            for(int n=0;n<100;n++) {
                if(hist[i][n]>0) System.out.printf("length,%d,%d,%d,%d%n",target,i,n,hist[i][n]);
                if(attempts[i][n]>0) System.out.printf("step,%d,%d,%d,%d,%d%n",target,i,n,attempts[i][n],grow[i][n]);
            }
        }
    }
}
