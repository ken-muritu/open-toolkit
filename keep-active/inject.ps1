param([uint32]$TargetPid,[string]$Text,[int]$MinMs=18,[int]$MaxMs=50)
# Types $Text into the console of process $TargetPid (a terminal-tab shell) as key events, then Enter. Needs no window focus.
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public class CI {
 [DllImport("kernel32.dll",SetLastError=true)] public static extern bool FreeConsole();
 [DllImport("kernel32.dll",SetLastError=true)] public static extern bool AttachConsole(uint pid);
 [DllImport("kernel32.dll",SetLastError=true,CharSet=CharSet.Unicode)] public static extern IntPtr CreateFile(string n,uint a,uint s,IntPtr sa,uint d,uint f,IntPtr t);
 [DllImport("kernel32.dll",SetLastError=true)] public static extern bool WriteConsoleInput(IntPtr h,IR[] b,uint n,out uint w);
 [DllImport("user32.dll")] public static extern short VkKeyScan(char c);
 [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint c,uint t);
 [StructLayout(LayoutKind.Explicit,Size=20)] public struct IR { [FieldOffset(0)] public ushort Type; [FieldOffset(4)] public int Down; [FieldOffset(8)] public ushort Rep; [FieldOffset(10)] public ushort VK; [FieldOffset(12)] public ushort Scan; [FieldOffset(14)] public char Ch; [FieldOffset(16)] public uint Ctrl; }
 public static bool Key(IntPtr h,char c,bool enter){ ushort vk=enter?(ushort)13:(ushort)(VkKeyScan(c)&0xff); var a=new IR[2];
  for(int i=0;i<2;i++){ a[i].Type=1; a[i].Down=i==0?1:0; a[i].Rep=1; a[i].VK=vk; a[i].Scan=(ushort)MapVirtualKey(vk,0); a[i].Ch=enter?'\r':c; a[i].Ctrl=0; }
  uint w; return WriteConsoleInput(h,a,2,out w); }
 public static IntPtr Open(uint pid){ FreeConsole(); if(!AttachConsole(pid)) return IntPtr.Zero; return CreateFile("CONIN$",0xC0000000,3,IntPtr.Zero,3,0,IntPtr.Zero); }
}
"@
$h=[CI]::Open($TargetPid); if($h -eq [IntPtr]::Zero -or $h -eq [IntPtr](-1)){ exit 2 }
foreach($c in $Text.ToCharArray()){ if(-not [CI]::Key($h,$c,$false)){ exit 3 }; Start-Sleep -Milliseconds (Get-Random -Minimum $MinMs -Maximum $MaxMs) }
Start-Sleep -Milliseconds 120; if(-not [CI]::Key($h,[char]13,$true)){ exit 3 }; exit 0
