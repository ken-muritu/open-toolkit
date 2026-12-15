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
$script:Name='typer'
$mx=New-Object Threading.Mutex($false,'Local\HPKeepTyper'); if(-not $mx.WaitOne(0)){ exit }   # single instance
Add-Type -AssemblyName System.Windows.Forms
Add-Type -TypeDefinition $cs
[void][W]::SetProcessDPIAware()
function FindTab($t){ foreach($h in [W]::All()){ if([W]::Cls($h) -eq 'CASCADIA_HOSTING_WINDOW_CLASS' -and [W]::Title($h) -eq $t){ return $h } }; return [IntPtr]::Zero }
function Focus($h){
  for($k=0;$k -lt 5;$k++){
    if([W]::IsIconic($h)){ [void][W]::ShowWindow($h,9) }
    switch($k){
      0 { [W]::keybd_event(0x12,0,0,[UIntPtr]::Zero); [W]::keybd_event(0x12,0,2,[UIntPtr]::Zero); [void][W]::SetForegroundWindow($h) }
      1 { [W]::SwitchToThisWindow($h,$true) }
      2 { $fg=[W]::GetForegroundWindow(); $pid2=0; $ft=if($fg -ne [IntPtr]::Zero){[W]::GetWindowThreadProcessId($fg,[ref]$pid2)}else{0}; $me=[W]::GetCurrentThreadId(); if($ft -ne 0){[void][W]::AttachThreadInput($me,$ft,$true)}; [void][W]::BringWindowToTop($h); [void][W]::SetForegroundWindow($h); if($ft -ne 0){[void][W]::AttachThreadInput($me,$ft,$false)} }
      3 { [void][W]::ShowWindow($h,2); Start-Sleep -Milliseconds 200; [void][W]::ShowWindow($h,9); [void][W]::SetForegroundWindow($h) }
      4 { [void][W]::SetWindowPos($h,[IntPtr](-1),0,0,0,0,3); [void][W]::SetWindowPos($h,[IntPtr](-2),0,0,0,0,3); [void][W]::SetForegroundWindow($h) }
    }
    Start-Sleep -Milliseconds 300; if([W]::GetForegroundWindow() -eq $h){ return $true } }
  $f=[W]::GetForegroundWindow(); Log "focus failed; foreground='$([W]::Title($f))' class=$([W]::Cls($f)) iconic=$([W]::IsIconic($h))"; return $false }
function Esc($c){ if('+^%~(){}[]'.Contains([string]$c)){ return '{'+$c+'}' }; return [string]$c }
function Glide($h){ $r=New-Object W+RECT; [void][W]::GetWindowRect($h,[ref]$r); $p=New-Object W+POINT; [void][W]::GetCursorPos([ref]$p)
  $x=$r.L+[int](($r.R-$r.L)*0.5); $y=$r.T+[int](($r.B-$r.T)*0.55); for($i=1;$i -le 25;$i++){ [void][W]::SetCursorPos([int]($p.X+($x-$p.X)*$i/25),[int]($p.Y+($y-$p.Y)*$i/25)); Start-Sleep -Milliseconds 5 } }
function TypeLine($h,$text){ foreach($c in $text.ToCharArray()){ if([W]::GetForegroundWindow() -ne $h){ return $false }; [Windows.Forms.SendKeys]::SendWait((Esc $c)); Start-Sleep -Milliseconds (Get-Random -Minimum 18 -Maximum 50) }
  Start-Sleep -Milliseconds 120; if([W]::GetForegroundWindow() -ne $h){ return $false }; [Windows.Forms.SendKeys]::SendWait('{ENTER}'); return $true }
function OpenTab($n){ $before=ShellPids; Start-Process wt.exe -ArgumentList '-w','activity','new-tab','--title',"Activity-$n",'--suppressApplicationTitle','powershell','-NoLogo','-NoExit','-Command','Set-Location @@DIR@@'
  for($i=0;$i -lt 30;$i++){ Start-Sleep 1; if((FindTab "Activity-$n") -ne [IntPtr]::Zero){ Start-Sleep 2; $np=@(ShellPids | ? {$before -notcontains $_}); if($np.Count){ $script:pids[$n]=$np[0] }; return $true } }; return $false }
function CloseOld($old,$n){
  if($script:pids[$old] -and ((FindTab "Activity-$old") -ne [IntPtr]::Zero)){ if(Inject $script:pids[$old] 'exit'){ Start-Sleep 2; if((FindTab "Activity-$old") -eq [IntPtr]::Zero){ return $true } } }   # switch to the previous tab, verify by window title, type exit
  $h=FindTab "Activity-$n"; if($h -eq [IntPtr]::Zero -or -not (Focus $h)){ return $false }
  [Windows.Forms.SendKeys]::SendWait('^+{TAB}'); Start-Sleep -Milliseconds 900
  $ho=FindTab "Activity-$old"; if($ho -eq [IntPtr]::Zero -or [W]::GetForegroundWindow() -ne $ho){ return $false }
  $ok=TypeLine $ho 'exit'; Start-Sleep 2; return ($ok -and ((FindTab "Activity-$old") -eq [IntPtr]::Zero)) }

$pids=@{}
function ShellPids(){ @(Get-CimInstance Win32_Process | ? {$_.Name -eq 'powershell.exe' -and $_.CommandLine -match 'Set-Location @@DIRRE@@'} | % { [int]$_.ProcessId }) }
function Inject($shpid,$text){ if(-not $shpid){ return $false }; $p=Start-Process powershell -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File',"$d\inject.ps1",'-TargetPid',$shpid,'-Text',"`"$text`"" -WindowStyle Minimized -PassThru -Wait; return ($p.ExitCode -eq 0) }
$cmds=@('ls','ls -Force','tree /f | select -First 25','git status','git log -5 --oneline','hostname','Get-Date','cls','whoami')
$n=1; $pendingOld=0; $fails=0; $typed=0; $last=''; $first=$true; $lastOwn=[W]::GetTickCount()
$adopt=$null; foreach($h in [W]::All()){ if([W]::Cls($h) -eq 'CASCADIA_HOSTING_WINDOW_CLASS' -and [W]::Title($h) -match '^Activity-(\d+)$'){ $adopt=[int]$Matches[1]; break } }
if($adopt){ $n=$adopt; $sp=ShellPids; if($sp.Count){ $pids[$n]=($sp | Sort-Object | Select-Object -Last 1) }; Log "adopted existing tab Activity-$n pid $($pids[$n])" } elseif(-not (OpenTab $n)){ Log 'could not open first tab'; Beat 'error' 'first tab failed' }
$born=Get-Date; Log "start pid $PID"
while(-not (Stopped)){
  try {
    Start-Sleep -Seconds (Get-Random -Minimum 3 -Maximum 7)
    $ctl=Ctl
    if($ctl.mode -eq 'pause'){ Beat 'paused' "typed=$typed last=$last"; continue }
    if([W]::InputDesktop() -ne 'Default'){ Beat 'blocked-locked' "typed=$typed last=$last"; continue }       # locked screen / secure desktop
    $li=New-Object W+LI; $li.cb=8; [void][W]::GetLastInputInfo([ref]$li); $idle=[W]::GetTickCount()-$li.t
    if($idle -lt 6000 -and ([W]::GetTickCount()-$lastOwn) -gt 8000){ Beat 'skipped-user-active' "typed=$typed last=$last"; continue }   # a person is using the PC
    $h=FindTab "Activity-$n"
    if($h -eq [IntPtr]::Zero){ Log "tab Activity-$n missing, reopening"; $n++; if(OpenTab $n){ $born=Get-Date }; Beat 'recovered' "tab $n"; continue }
    $rot=[double]$ctl.rotateMinutes; if($rot -lt 1){ $rot=30 }
    if(((Get-Date)-$born).TotalMinutes -ge $rot -and $pendingOld -eq 0){
      $old=$n; $n++; if(OpenTab $n){ $born=Get-Date; $pendingOld=$old; Log "rotated: opened Activity-$n" } else { $n=$old; Log 'rotation: new tab failed' }
    }
    if($pendingOld -ne 0){ if(CloseOld $pendingOld $n){ Log "closed Activity-$pendingOld"; $pendingOld=0; $fails=0 } else { $fails++; Log "close of Activity-$pendingOld failed ($fails)"; if($fails -ge 5){ Beat 'warn-old-tab-open' "Activity-$pendingOld"; $pendingOld=0; $fails=0 } }
      $lastOwn=[W]::GetTickCount(); continue }
    Glide $h
    $okf=Focus $h
    if(-not $okf){
      $c=if($first){ $first=$false; 'cd ~' } else { $cmds | Get-Random }
      if(Inject $pids[$n] $c){ $typed++; $last=$c; Beat 'ok-console' "typed=$typed last=$c tab=$n (no window focus)" } else { Beat 'blocked-focus' 'focus and console typing both failed' }
    } elseif($true){
      $c=if($first){ $first=$false; 'cd ~' } else { $cmds | Get-Random }
      if(TypeLine $h $c){ $typed++; $last=$c; Beat 'ok' "typed=$typed last=$c tab=$n" } else { Beat 'blocked-focus-lost' "aborted while typing: $c" }
    }
    $lastOwn=[W]::GetTickCount()
  } catch { Log "error: $($_.Exception.Message)"; Beat 'error' $_.Exception.Message; Start-Sleep 5 }
}
Beat 'stopped' ''; Log 'stopped'; [void]$mx.ReleaseMutex()
