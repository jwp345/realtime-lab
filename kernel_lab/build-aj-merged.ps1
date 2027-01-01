# Avoid adding classpath directories relative to the original AI server.
param([string]$Javac='javac')
$ErrorActionPreference='Stop'
$pressure=(Get-Content -Raw bin/aj-slot/Pressure.java).Replace('AJ.init();','AJ.init(); preload();')
$pre=@'
    private static void preload() throws Exception {
        String group=System.getProperty("aj.preload","off");
        if (group.equals("wrap") || group.equals("both"))
            Class.forName("io.netty.buffer.SimpleLeakAwareByteBuf");
        if (group.equals("track") || group.equals("both")) {
            Class.forName("io.netty.util.ResourceLeakDetector$DefaultResourceLeak");
            Class.forName("io.netty.util.ResourceLeakDetector$TraceRecord");
        }
    }
    public static void main
'@
foreach ($name in 'random','fixed','factor') {
    if ($name -eq 'factor') {
        $pre=$pre.Replace('String group=System.getProperty("aj.preload","off");',@'
        String group=System.getProperty("aj.preload","off");
        String leak="io.netty.util.ResourceLeakDetector$DefaultResourceLeak";
        if (group.equals("tracker")) Class.forName(leak);
        if (group.equals("record")) Class.forName("io.netty.util.ResourceLeakDetector$TraceRecord");
        if (group.equals("link")) Class.forName(leak,false,Pressure.class.getClassLoader());
'@)
    }
    $dir="bin/aj-$name"
    New-Item -ItemType Directory -Force $dir | Out-Null
    $pressure.Replace('public static void main',$pre) | Set-Content -Encoding utf8NoBOM "$dir/Pressure.java"
    $extra=@()
    if ($name -ne 'random') { $extra=@('bin/aj-force/AbstractByteBufAllocator.java') }
    & $Javac --release 21 -cp 'server/build/install/server/lib/*' -d $dir bin/replay/Timeline.java kernel_lab/Slot.java bin/aj-slot/AJ.java "$dir/Pressure.java" bin/aj-slot/AbstractNioByteChannel.java @extra
    if ($LASTEXITCODE) { throw 'javac merged' }
}
