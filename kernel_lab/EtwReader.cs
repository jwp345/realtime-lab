using System;
using System.IO;
using System.Collections.Generic;
using System.Runtime.InteropServices;

// Win64 EVENT_TRACE_LOGFILEW and EVENT_RECORD fields used for offline CSwitch.
public static class LabEtw {
    [UnmanagedFunctionPointer(CallingConvention.Winapi)]
    delegate void Consume(IntPtr record);
    [StructLayout(LayoutKind.Explicit, Size=448)]
    struct Log {
        [FieldOffset(0)] public IntPtr FileName;
        [FieldOffset(28)] public uint Mode;
        [FieldOffset(168)] public uint Lost;
        [FieldOffset(396)] public uint BuffersLost;
        [FieldOffset(424)] public IntPtr Callback;
    }
    [StructLayout(LayoutKind.Explicit, Size=112)]
    struct Record {
        [FieldOffset(16)] public long Stamp;
        [FieldOffset(24)] public Guid Provider;
        [FieldOffset(45)] public byte Opcode;
        [FieldOffset(80)] public byte Cpu;
        [FieldOffset(86)] public ushort Length;
        [FieldOffset(96)] public IntPtr Data;
    }
    [DllImport("advapi32.dll",EntryPoint="OpenTraceW",SetLastError=true)]
    static extern ulong OpenTrace(ref Log log);
    [DllImport("advapi32.dll")] static extern uint ProcessTrace(ref ulong handle,uint n,IntPtr a,IntPtr b);
    [DllImport("advapi32.dll")] static extern uint CloseTrace(ulong h);
    public static void Read(string path,string root,bool load=false) {
        if(IntPtr.Size!=8)throw new PlatformNotSupportedException();
        var tids=new HashSet<int>();
        foreach(var l in File.ReadLines(root+".tids"))tids.Add(int.Parse(l));
        var thread=new Guid("3d6fa8d1-fe05-11d0-9dda-00c04fd7ba7c");
        int all=0;
        var lines=new List<string>();
        var states=new List<string>();
        var slices=new List<string>();
        var last=new long[256];
        var current=new int[256];
        int broken=0;
        Consume consume = p => {
            var e=Marshal.PtrToStructure<Record>(p);
            if(e.Opcode!=36||e.Provider!=thread||e.Length<16)return;
            all++;
            int next=Marshal.ReadInt32(e.Data),prev=Marshal.ReadInt32(e.Data,4);
            if(load) {
                long t=(e.Stamp-116444736000000000L)*100;
                int cpu=e.Cpu;
                if(last[cpu]!=0) {
                    if(current[cpu]!=prev || last[cpu]>t)broken++;
                    int kind=prev==0?0:tids.Contains(prev)?1:2;
                    slices.Add(last[cpu]+" "+t+" "+cpu+" "+kind);
                }
                current[cpu]=next;
                last[cpu]=t;
            }
            if(!tids.Contains(next)&&!tids.Contains(prev))return;
            lines.Add(((e.Stamp-116444736000000000L)*100)+" "+(tids.Contains(prev)?prev:0)+" "+(tids.Contains(next)?next:0));
            states.Add(e.Cpu+" "+Marshal.ReadByte(e.Data,14)+" "+Marshal.ReadByte(e.Data,12));
        };
        var log=new Log{FileName=Marshal.StringToHGlobalUni(path),Mode=0x10000000,Callback=Marshal.GetFunctionPointerForDelegate(consume)};
        try {
            ulong h=OpenTrace(ref log);
            if(h==ulong.MaxValue)throw new Exception("OpenTrace "+Marshal.GetLastWin32Error());
            try {
                uint status=ProcessTrace(ref h,1,IntPtr.Zero,IntPtr.Zero);
                if(status!=0)throw new Exception("ProcessTrace "+status);
            } finally {CloseTrace(h);}
        } finally {GC.KeepAlive(consume);Marshal.FreeHGlobal(log.FileName);}
        var summary="switches "+all+" WSL "+lines.Count+" lost "+log.Lost+" buffers_lost "+log.BuffersLost;
        Console.WriteLine(summary);
        if(log.Lost!=0||log.BuffersLost!=0||lines.Count==0)throw new Exception("incomplete trace");
        File.WriteAllLines(root+".cs",lines);
        File.WriteAllLines(root+".states",states);
        File.WriteAllText(root+".counts",summary);
        if(load) {
            Console.WriteLine("discontinuities "+broken);
            if(broken!=0)throw new Exception("inconsistent CPU switch sequence");
            File.WriteAllLines(root+".load",slices);
        }
    }
}
