package lab;

import java.io.*;
import java.nio.file.*;
import java.util.concurrent.*;
import java.util.zip.GZIPOutputStream;

// Exactly one case runs at a time. Submission and Future.get publish the state
// to the two workers and back. No clock or shared increment on the CAS path.
public final class Events {
    public static final boolean replay = System.getProperty("plan") != null;
    static final int[][][] data = new int[512][37][8];
    static final String[] plans = new String[512];
    static int current = -1;
    static CountDownLatch ready, won;
    static boolean ownerFirst;
    static String bits;

    static void load() throws IOException {
        if (replay) {
            for(String line:Files.readAllLines(Paths.get(System.getProperty("plan")))) {
                if(line.startsWith("id,")) continue;
                plans[Integer.parseInt(line.split(",")[0])]=line;
            }
        }
    }

    static void start(int i) {
        if(replay) {
            String[] row=plans[i].split(",");
            ownerFirst=row[1].equals("O");
            bits=row[2];
            ready=new CountDownLatch(2);
            won=new CountDownLatch(1);
        }
        current=i;
    }

    static void await(CountDownLatch gate) {
        try {
            if(!gate.await(4,TimeUnit.SECONDS)) throw new AssertionError("gate timeout");
        } catch(InterruptedException e) { throw new AssertionError(e); }
    }

    public static void before(int n,Object hint) {
        if(current<0 || n!=3) return;
        ready.countDown();
        await(ready);
        if((hint!=null)!=ownerFirst) await(won);
    }

    public static int decide(Object hint,int draw) {
        if(current<0 || !(hint instanceof String) || !((String)hint).startsWith("LATER-")) return draw;
        // For a replaced head only the zero/nonzero decision is recoverable.
        return bits.charAt(Integer.parseInt(((String)hint).substring(6)))-'0';
    }

    public static void after(int n,Object hint,int bound,int raw,int used,boolean ok,int size) {
        if(current<0) return;
        int op;
        if(n<3) op=n; // CASE and retain
        else if(hint==null) op=4; // release
        else if(((String)hint).startsWith("OWNER-")) op=3;
        else op=5+Integer.parseInt(((String)hint).substring(6));
        // For the two racers depth cannot shrink. Only one failed attempt
        // is possible, always on the head of size 3. Reserve slot 0 for it.
        int seq=!ok?0:op==3 || op==4?n:op;
        int[] row=data[current][seq];
        if(row[0]!=0 || (!ok && n!=3)) throw new AssertionError("unexpected CAS");
        row[0]=op;
        row[1]=n;
        row[2]=bound;
        row[3]=raw;
        row[4]=used;
        row[5]=ok?1:0;
        row[6]=size;
        row[7]=seq;
        if(replay && ok && n==3) won.countDown();
    }

    static void save(String name) throws IOException {
        try(PrintWriter f=new PrintWriter(new GZIPOutputStream(new FileOutputStream(name+".csv.gz")))) {
            f.println("case,op,n,bound,raw,used,success,candidate_size,publication");
            for(int i=0;i<data.length;i++) {
                for(int[] row:data[i]) if(row[0]!=0) {
                    f.print(i);
                    for(int v:row) { f.print(','); f.print(v); }
                    f.println();
                }
            }
            if(f.checkError()) throw new IOException();
        }
    }
}
