$d='@@DIR@@'
function Ctl { try { $c=Get-Content "$d\control.json" -Raw | ConvertFrom-Json; if(-not $c.mode){throw 'x'}; return $c } catch { return [pscustomobject]@{mode='run';rotateMinutes=30} } }
function Stopped { return ((Test-Path "$d\STOP") -or ((Ctl).mode -eq 'stop')) }
function Beat($state,$detail){ try { [pscustomobject]@{script=$script:Name;pid=$PID;ts=[DateTimeOffset]::UtcNow.ToUnixTimeSeconds();state=$state;detail="$detail"} | ConvertTo-Json -Compress | Set-Content "$d\hb-$($script:Name).json" -Encoding ascii } catch {} }
function Log($m){ try { Add-Content "$d\$($script:Name).log" "$(Get-Date -Format 'MM-dd HH:mm:ss') $m"; if((Get-Item "$d\$($script:Name).log").Length -gt 400KB){ Get-Content "$d\$($script:Name).log" -Tail 500 | Set-Content "$d\$($script:Name).log" } } catch {} }

$cs=@'
using System; using System.Text; using System.Runtime.InteropServices; using System.Collections.Generic;
public class W {
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
 [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
 [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
 [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h,int c);
 [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
 [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr h,bool a);
 [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
 [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h,IntPtr after,int x,int y,int cx,int cy,uint f);
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
 [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a,uint b,bool f);
 [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
 [DllImport("user32.dll")] public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h,out RECT r);
 [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);
 [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h,StringBuilder s,int n);
 [DllImport("user32.dll")] public static extern bool EnumWindows(EP cb,IntPtr l);
 [DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LI i);
 [DllImport("user32.dll")] public static extern IntPtr OpenInputDesktop(uint f,bool i,uint a);
 [DllImport("user32.dll")] public static extern bool CloseDesktop(IntPtr h);
 [DllImport("user32.dll")] public static extern bool GetUserObjectInformation(IntPtr h,int i,StringBuilder b,int n,out int l);
 [DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);
 [DllImport("kernel32.dll")] public static extern uint GetTickCount();
 public delegate bool EP(IntPtr h,IntPtr l);
 [StructLayout(LayoutKind.Sequential)] public struct POINT{public int X,Y;}
 [StructLayout(LayoutKind.Sequential)] public struct RECT{public int L,T,R,B;}
 [StructLayout(LayoutKind.Sequential)] public struct LI{public uint cb,t;}
 public static List<IntPtr> All(){var l=new List<IntPtr>();EnumWindows((h,x)=>{l.Add(h);return true;},IntPtr.Zero);return l;}
 public static string Title(IntPtr h){var s=new StringBuilder(256);GetWindowText(h,s,256);return s.ToString();}
 public static string Cls(IntPtr h){var s=new StringBuilder(256);GetClassName(h,s,256);return s.ToString();}
 public static string InputDesktop(){IntPtr h=OpenInputDesktop(0,false,0x100); if(h==IntPtr.Zero) return "none"; var b=new StringBuilder(256);int l; GetUserObjectInformation(h,2,b,256,out l); CloseDesktop(h); return b.ToString();}
}
'@
$script:Name='hover'
$mx=New-Object Threading.Mutex($false,'Local\HPKeepHover'); if(-not $mx.WaitOne(0)){ exit }
Add-Type -TypeDefinition $cs
[void][W]::SetProcessDPIAware()
function Glide($x,$y){ $p=New-Object W+POINT; [void][W]::GetCursorPos([ref]$p); $n=25
  for($i=1;$i -le $n;$i++){ [void][W]::SetCursorPos([int]($p.X+($x-$p.X)*$i/$n),[int]($p.Y+($y-$p.Y)*$i/$n)); Start-Sleep -Milliseconds 6 } }
Log "start pid $PID"; $sweeps=0
while(-not (Stopped)){
  try {
    if((Ctl).mode -eq 'pause'){ [void][W]::SetThreadExecutionState([uint32]2147483648); Beat 'paused' "sweeps=$sweeps"; Start-Sleep 5; continue }
    $term=$false; foreach($h in [W]::All()){ if([W]::Cls($h) -eq 'CASCADIA_HOSTING_WINDOW_CLASS'){ $term=$true; break } }
    if(-not $term){ [void][W]::SetThreadExecutionState([uint32]2147483648); Beat 'idle-no-terminal' "sweeps=$sweeps"; Start-Sleep 5; continue }
    [void][W]::SetThreadExecutionState([uint32]2147483651)   # keep system and display awake while a terminal is open
    foreach($h in [W]::All()){ if([W]::Cls($h) -eq 'CASCADIA_HOSTING_WINDOW_CLASS' -and [W]::IsIconic($h) -and ([W]::Title($h) -like 'Activity-*')){ [void][W]::ShowWindow($h,9) } }   # keep the Activity window visible
    if([W]::InputDesktop() -ne 'Default'){ Beat 'blocked-locked' "sweeps=$sweeps"; Start-Sleep 10; continue }
    $wins=@(); foreach($h in [W]::All()){ if(-not [W]::IsWindowVisible($h) -or [W]::IsIconic($h)){continue}; if([W]::Title($h) -eq ''){continue}
      $r=New-Object W+RECT; [void][W]::GetWindowRect($h,[ref]$r); $w=$r.R-$r.L; $hh=$r.B-$r.T; if($w -lt 250 -or $hh -lt 200){continue}
      if([W]::Cls($h) -match 'Progman|WorkerW|Shell_TrayWnd'){continue}; $wins+=,@($r,$w,$hh) }
    foreach($e in $wins){ if(Stopped){break}; $r=$e[0];$w=$e[1];$hh=$e[2]
      foreach($f in @(@(0.25,0.35),@(0.75,0.35),@(0.75,0.75),@(0.25,0.75),@(0.5,0.55))){ Glide ($r.L+[int]($w*$f[0])) ($r.T+[int]($hh*$f[1])); Start-Sleep -Milliseconds 120 } }
    $sweeps++; Beat 'ok' "sweeps=$sweeps windows=$($wins.Count)"
    for($s=0;$s -lt 6 -and -not (Stopped);$s++){ Start-Sleep -Seconds 1 }
  } catch { Log "error: $($_.Exception.Message)"; Beat 'error' $_.Exception.Message; Start-Sleep 5 }
}
[void][W]::SetThreadExecutionState([uint32]2147483648); Beat 'stopped' ''; Log 'stopped'; [void]$mx.ReleaseMutex()
