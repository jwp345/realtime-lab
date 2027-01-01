package an;

import jdk.internal.org.objectweb.asm.*;
import java.nio.file.*;
import java.io.*;
import static jdk.internal.org.objectweb.asm.Opcodes.*;

// Add straight-line calls only. The before hook returns before Throwable captures a stack.
public class Patch {
    static void patch(String dir, String name, String method, String prefix) throws Exception {
        String path = "io/netty/" + name + ".class";
        ClassReader reader = new ClassReader(Patch.class.getClassLoader().getResourceAsStream(path));
        ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);
        int[] hits = {0};
        reader.accept(new ClassVisitor(ASM8, writer) {
            public MethodVisitor visitMethod(int a, String n, String d, String s, String[] ex) {
                MethodVisitor base = super.visitMethod(a,n,d,s,ex);
                boolean record = dir.endsWith("/probe") && method.equals("close") && n.equals("record0");
                if (!record && (!method.equals(n) || (n.equals("close") && !d.equals("()Z")))) return base;
                String hook = record ? "record" : prefix;
                hits[0]++;
                return new MethodVisitor(ASM8,base) {
                    public void visitCode() {
                        super.visitCode();
                        mv.visitMethodInsn(INVOKESTATIC,"an/Echo", hook+"Begin","()V",false);
                    }
                    public void visitInsn(int op) {
                        if (op==ARETURN || op==IRETURN || op==RETURN) {
                            if (op==ARETURN) mv.visitInsn(DUP);
                            else mv.visitVarInsn(ALOAD,0);
                            mv.visitMethodInsn(INVOKESTATIC,"an/Echo", hook+"End","(Ljava/lang/Object;)V",false);
                        }
                        super.visitInsn(op);
                    }
                };
            }
        },0);
        if (hits[0]!=(method.equals("close") && dir.endsWith("/probe")?2:1)) throw new AssertionError(path);
        Path file = Path.of(dir,path);
        Files.createDirectories(file.getParent());
        Files.write(file,writer.toByteArray());
    }
    public static void main(String[] args) throws Exception {
        patch(args[0],"buffer/PooledByteBufAllocator","newDirectBuffer","alloc");
        patch(args[1],"util/ResourceLeakDetector","track0","track");
        patch(args[1],"util/ResourceLeakDetector$DefaultResourceLeak","close","close");
        patch(args[2],"util/ResourceLeakDetector$DefaultResourceLeak","close","close");
    }
}
