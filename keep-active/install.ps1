<#
 Run on the Windows laptop, as YOURSELF (not administrator), while logged in to the desktop you will use remotely.
   .\install.ps1           install and start
   .\install.ps1 -Remove   stop and remove everything
 Needs Windows Terminal (wt.exe, free from the Microsoft Store).
 What it does: a terminal window "Activity" in which real read-only commands (ls, git status...) are typed
 every few seconds, the pointer hovers over open windows, the laptop is kept awake, and the tab is swapped
 for a fresh one every 30 minutes. A watchdog restarts anything that stops. It never clicks and never
 types outside its own tab. It pauses while you are using the computer.
#>
param([switch]$Remove)
$ErrorActionPreference='Stop'
$dir="$env:USERPROFILE\keepalive"; $here=Split-Path -Parent $MyInvocation.MyCommand.Path
$tasks='HoverKeepAlive','ActivityTyper','KeepAliveWatchdog'
function Stop-Mine { Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'powershell.exe' -and $_.CommandLine -match [regex]::Escape($dir) } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue } }
if($Remove){
  Set-Content "$dir\control.json" '{"mode":"stop","rotateMinutes":30}' -ErrorAction SilentlyContinue
  foreach($t in $tasks){ schtasks /Delete /TN $t /F 2>$null | Out-Null }
  Start-Sleep 3; Stop-Mine; powercfg /requestsoverride 2>$null | Out-Null
  Write-Host "Removed. (Folder $dir left in place; delete it if you like.)"; return }
if(-not (Get-Command wt.exe -ErrorAction SilentlyContinue)){ throw 'Windows Terminal (wt.exe) is not installed. Install it from the Microsoft Store, then re-run.' }
New-Item -ItemType Directory -Force $dir | Out-Null
foreach($f in 'common','typer','hover','watchdog','probe','inject'){
  $t=(Get-Content "$here\$f.ps1" -Raw).Replace('@@DIRRE@@',[regex]::Escape($dir)).Replace('@@DIR@@',$dir)
  Set-Content "$dir\$f.ps1" $t -Encoding UTF8 }
Set-Content "$dir\control.json" '{"mode":"run","rotateMinutes":30}' -Encoding ascii
$run="powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File"   # Minimized, NOT Hidden: hidden windows cannot move the pointer
schtasks /Create /TN HoverKeepAlive  /SC ONLOGON /RU $env:USERNAME /IT /RL LIMITED /TR "$run $dir\hover.ps1" /F | Out-Null
schtasks /Create /TN ActivityTyper   /SC ONLOGON /RU $env:USERNAME /IT /RL LIMITED /TR "$run $dir\typer.ps1" /F | Out-Null
schtasks /Create /TN KeepAliveWatchdog /SC MINUTE /MO 5 /RU $env:USERNAME /IT /RL LIMITED /TR "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $dir\watchdog.ps1" /F | Out-Null
schtasks /Run /TN HoverKeepAlive | Out-Null; schtasks /Run /TN ActivityTyper | Out-Null
Write-Host "Installed in $dir and started. Control it by editing $dir\control.json: mode = run | pause | stop."
Write-Host "Remove everything: .\install.ps1 -Remove"
