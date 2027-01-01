package lab;

import java.nio.file.*;
import jdk.internal.org.objectweb.asm.*;
import static jdk.internal.org.objectweb.asm.Opcodes.*;

// Modify only a temporary classpath copy. Leave Netty's branch and return values intact.
public final class Patch {
    public static void main(String[] args) throws Exception {
        String prefix = "io/netty/util/ResourceLeakDetector$";
        String file = prefix + "DefaultResourceLeak.class";
        ClassReader in = new ClassReader(Patch.class.getClassLoader().getResourceAsStream(file));
        ClassWriter out = new ClassWriter(in, ClassWriter.COMPUTE_MAXS);
        int[] sites = new int[2];
        in.accept(new ClassVisitor(ASM8,out) {
            public MethodVisitor visitMethod(int a,String name,String desc,String sig,String[] ex) {
                MethodVisitor base=super.visitMethod(a,name,desc,sig,ex);
                if (!name.equals("record0") || !desc.equals("(Ljava/lang/Object;)V")) return base;
                return new MethodVisitor(ASM8,base) {
                    public void visitMethodInsn(int op,String owner,String method,String d,boolean itf) {
                        super.visitMethodInsn(op,owner,method,d,itf);
                        if (op==INVOKESPECIAL && owner.equals(prefix+"TraceRecord") && method.equals("<init>")) {
                            sites[0]++;
                            mv.visitMethodInsn(INVOKESTATIC,"lab/Race","constructed","()V",false);
                        }
                        if (owner.equals("java/util/concurrent/atomic/AtomicReferenceFieldUpdater")
                                && method.equals("compareAndSet")) {
                            sites[1]++;
                            mv.visitInsn(DUP);
                            mv.visitMethodInsn(INVOKESTATIC,"lab/Race","cas","(Z)V",false);
                        }
                    }
                };
            }
        },0);
        if (sites[0]!=2 || sites[1]!=1) throw new AssertionError("unexpected record0");
        Path target=Path.of(args[0],file);
        Files.createDirectories(target.getParent());
        Files.write(target,out.toByteArray());
    }
}
