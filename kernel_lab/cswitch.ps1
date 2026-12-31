# Export only switches that involve the local WSL VM. Intermediate IDs stay in bin.
param([Parameter(Mandatory)][string]$EtwDir,[Parameter(Mandatory)][int]$Index,
      [Parameter(Mandatory)][string]$Trial)
$ErrorActionPreference='Stop'
if (!('LabSwitch' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Diagnostics.Eventing.Reader;
using System.IO;
public static class LabSwitch {
    static uint U32(string s,int p) {
        uint n=0;
        for(int i=0;i<4;i++) n|=(uint)Convert.ToByte(s.Substring(p+2*i,2),16)<<(8*i);
        return n;
    }
    public static void Read(string path,string root) {
        var ids=new HashSet<uint>();
        foreach(var l in File.ReadLines(root+".tids"))ids.Add(uint.Parse(l));
        int total=0,matched=0;
        var q=new EventLogQuery(path,PathType.FilePath);
        var thread=new Guid("3d6fa8d1-fe05-11d0-9dda-00c04fd7ba7c");
        using(var rd=new EventLogReader(q))
        using(var wr=new StreamWriter(root+".switch")){
            rd.BatchSize=512;
            while(true){
                using(var e=rd.ReadEvent()){
                    if(e==null)break;
                    if(e.Opcode!=36 || e.ProviderId!=thread)continue;
                    total++;
                    string xml=e.ToXml();
                    int p=xml.IndexOf("<EventPayload>");
                    if(p<0)throw new Exception("Expected raw CSwitch payload");
                    p+=14;
                    uint next=U32(xml,p),prev=U32(xml,p+8);
                    if(!ids.Contains(next)&&!ids.Contains(prev))continue;
                    var stamp=(e.TimeCreated.Value.ToUniversalTime().Ticks-621355968000000000L)*100;
                    wr.WriteLine("{0} {1} {2}",stamp,ids.Contains(prev)?prev:0,ids.Contains(next)?next:0);
                    matched++;
                }
            }
        }
        Console.WriteLine("switches {0} WSL {1}",total,matched);
    }
}
'@ -ReferencedAssemblies System.Diagnostics.EventLog,System.Collections,System.Runtime,System.Console
}
[LabSwitch]::Read((Resolve-Path "$EtwDir/host$Index.etl").Path,"$PWD/bin/$Trial")
