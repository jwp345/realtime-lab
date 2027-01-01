package lab;

import java.nio.file.*;
import jdk.internal.org.objectweb.asm.*;
import static jdk.internal.org.objectweb.asm.Opcodes.*;

public final class Probe {
    public static void main(String[] args) throws Exception {
        String file="io/netty/util/ResourceLeakDetector$DefaultResourceLeak.class";
        ClassReader in=new ClassReader(Probe.class.getClassLoader().getResourceAsStream(file));
        ClassWriter out=new ClassWriter(in,ClassWriter.COMPUTE_MAXS);
        int[] sites=new int[2];
        in.accept(new ClassVisitor(ASM8,out) {
            public MethodVisitor visitMethod(int a,String name,String d,String sig,String[] ex) {
                MethodVisitor m=super.visitMethod(a,name,d,sig,ex);
                if (!name.equals("record0")) return m;
                return new MethodVisitor(ASM8,m) {
                    public void visitVarInsn(int op,int slot) {
                        if (op==ISTORE && slot==6) sites[0]++;
                        super.visitVarInsn(op,slot);
                    }
                    public void visitMethodInsn(int op,String owner,String method,String desc,boolean itf) {
                        super.visitMethodInsn(op,owner,method,desc,itf);
                        if (owner.equals("java/util/concurrent/atomic/AtomicReferenceFieldUpdater")
                                && method.equals("compareAndSet")) {
                            sites[1]++;
                            mv.visitInsn(DUP);
                            mv.visitVarInsn(ILOAD,6); // numElements, netty-common 4.2.22.Final
                            if(args.length==1) {
                                mv.visitMethodInsn(INVOKESTATIC,"lab/Broadcast","count","(ZI)V",false);
                            } else {
                                mv.visitVarInsn(ALOAD,0);
                                mv.visitMethodInsn(INVOKESTATIC,"lab/Broadcast","identify","(ZILjava/lang/Object;)V",false);
                            }
                        }
                    }
                };
            }
        },0);
        if(sites[0]!=1 || sites[1]!=1) throw new AssertionError();
        Path target=Path.of(args[0],file);
        Files.createDirectories(target.getParent());
        Files.write(target,out.toByteArray());
    }
}
