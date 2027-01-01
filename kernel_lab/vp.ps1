# 03-AD. Sample one Hyper-V VP, never publish instance names.
param([int]$Seconds=2,[int]$VP=10,[string]$OutFile='bin/vp.csv',[string]$Trial='',
      [string]$EtwDir='', [int]$Index=0)
$ErrorActionPreference = 'Stop'
$names = @(Get-CimInstance Win32_PerfRawData_HvStats_HyperVHypervisorVirtualProcessor |
    Where-Object Name -Like "*:Hv VP $VP" | Select-Object -ExpandProperty Name)
if (!$Trial -and $names.Count -ne 1) { throw 'Need an unambiguous VP instance' }
if (-not ('LabVP' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Diagnostics;
using System.Runtime.InteropServices;
public static class LabVP {
    [StructLayout(LayoutKind.Sequential)]
    struct Raw { public uint status, low, high; public long first, second; public uint multi; }
    [DllImport("pdh.dll")] static extern uint PdhOpenQueryW(IntPtr s,IntPtr u,out IntPtr q);
    [DllImport("pdh.dll", CharSet=CharSet.Unicode)] static extern uint PdhAddEnglishCounterW(IntPtr q,string p,IntPtr u,out IntPtr c);
    [DllImport("pdh.dll")] static extern uint PdhCollectQueryData(IntPtr q);
    [DllImport("pdh.dll")] static extern uint PdhGetRawCounterValue(IntPtr c,out uint type,out Raw value);
    [DllImport("pdh.dll")] static extern uint PdhCloseQuery(IntPtr q);
    [DllImport("kernel32.dll")] static extern void GetSystemTimePreciseAsFileTime(out long stamp);
    public static long Now(){long t;GetSystemTimePreciseAsFileTime(out t);return (t-116444736000000000L)*100;}
    public static string Sync(Process guest){
        long lo=long.MinValue,hi=long.MaxValue;
        for(int i=0;i<100;i++){
            long a=Now();
            guest.StandardInput.WriteLine("stamp");
            long stamp=long.Parse(guest.StandardOutput.ReadLine());
            long b=Now();
            lo=Math.Max(lo,a-stamp);hi=Math.Min(hi,b-stamp);
        }
        if(lo>hi)throw new Exception("inconsistent clocks");
        return lo+","+hi;
    }
    static void Check(uint s){if (s!=0) throw new Exception(s.ToString("X"));}
    public static void Run(string name,int seconds,string file,Process guest) {
        IntPtr q; Check(PdhOpenQueryW(IntPtr.Zero,IntPtr.Zero,out q));
        try {
            var c = new IntPtr[3];
            var labels = new[]{"% Total Run Time","CPU Wait Time Per Dispatch","Logical Processor Dispatches/sec"};
            for(int i=0;i<c.Length;i++)
                Check(PdhAddEnglishCounterW(q,@"\Hyper-V Hypervisor Virtual Processor("+name+@")\"+labels[i],IntPtr.Zero,out c[i]));
            var r = new Raw[3];
            var rows = new List<string>{"start,end,run,base,wait,count,dispatch"};
            Check(PdhCollectQueryData(q));
            if(guest!=null)guest.StandardInput.WriteLine("go");
            var clock = Stopwatch.StartNew();
            while(clock.Elapsed.TotalSeconds<seconds){
                long t=Now();
                Check(PdhCollectQueryData(q));
                for(int i=0;i<c.Length;i++){
                    uint type;
                    Check(PdhGetRawCounterValue(c[i],out type,out r[i]));
                    if(r[i].status>1) throw new Exception("invalid counter "+r[i].status);
                }
                long b=Now();
                rows.Add(String.Join(",",t,b,r[0].first,r[0].second,r[1].first,r[1].second,r[2].first));
                while(Now()-t<200000) System.Threading.Thread.SpinWait(20);
            }
            File.WriteAllLines(file,rows);
        } finally {PdhCloseQuery(q);}
    }
}
'@
}
if (!$Trial) {
    [LabVP]::Run($names[0],$Seconds,$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutFile),$null)
    return
}
if ($Trial -notmatch '^(same|apart|quiet|quietbase|quietsplit)[0-9]+$') { throw 'Unexpected trial' }
$p = [Diagnostics.ProcessStartInfo]::new('wsl.exe')
$p.RedirectStandardInput=$true
$p.RedirectStandardOutput=$true
$p.UseShellExecute=$false
$p.WorkingDirectory=$PWD.Path
$p.CreateNoWindow=$true
foreach ($arg in @('-u','root','--exec','unshare','-n','bash','-c',
    'export PATH="$PWD/../../work/jre/bin:$PATH" LAB_ETW="$2"; exec python3 -Bu kernel_lab/hostrun.py "$1"','lab',$Trial,$EtwDir)) {
    $p.ArgumentList.Add($arg)
}
$guest=[Diagnostics.Process]::Start($p)
try {
    $guest.StandardInput.NewLine="`n"
    $guest.StandardInput.AutoFlush=$true
    if ($guest.StandardOutput.ReadLine() -ne 'begin') { throw 'Guest not ready' }
    $names = @(Get-CimInstance Win32_PerfRawData_HvStats_HyperVHypervisorVirtualProcessor |
        Where-Object Name -Like "*:Hv VP $VP" | Select-Object -ExpandProperty Name)
    if ($names.Count -ne 1) { throw 'Need one VP' }
    $before=[LabVP]::Sync($guest)
    $guest.StandardInput.WriteLine('go')
    if ($guest.StandardOutput.ReadLine() -ne 'probes') { throw 'Probes unavailable' }
    if ($EtwDir) {
        try {
            New-Item -ItemType File "$EtwDir/start$Index" | Out-Null
            $limit=[Diagnostics.Stopwatch]::StartNew()
            while (!(Test-Path "$EtwDir/active$Index")) {
                if ($limit.Elapsed.TotalSeconds -gt 5) {throw 'No ETW session'}
                Start-Sleep -Milliseconds 50
            }
            (Get-Process VmmemWSL).Threads.Id | Set-Content -Encoding ascii "bin/$Trial.tids"
            $guest.StandardInput.WriteLine('go')
            Start-Sleep -Seconds 6
        } finally {
            New-Item -ItemType File "$EtwDir/stop$Index" | Out-Null
        }
    } else {
        [LabVP]::Run($names[0],4,"$PWD/bin/$Trial.vp",$guest)
    }
    if ($guest.StandardOutput.ReadLine() -ne 'done') { throw 'Trial failed' }
    $after=[LabVP]::Sync($guest)
    $guest.WaitForExit()
    if ($guest.ExitCode) { throw 'Guest failed' }
    @($before,$after) | Set-Content -Encoding ascii "bin/$Trial.sync"
    Write-Output "$Trial offset bounds ns $before $after"
} finally {
    $guest.StandardInput.Close()
    $guest.Dispose()
}
