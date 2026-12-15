$ErrorActionPreference="SilentlyContinue"
$d='@@DIR@@'; $now=[DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
function J($n){ try { Get-Content "$d\hb-$n.json" -Raw | ConvertFrom-Json } catch { $null } }
$ps=Get-CimInstance Win32_Process
$h="$env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt"
[pscustomobject]@{
  now=$now; boot=[int64](([DateTimeOffset](Get-CimInstance Win32_OperatingSystem).LastBootUpTime).ToUnixTimeSeconds())
  control=$(try { Get-Content "$d\control.json" -Raw | ConvertFrom-Json } catch { $null })
  typerProcs=@($ps | Where-Object {$_.Name -eq 'powershell.exe' -and $_.CommandLine -match 'typer\.ps1'}).Count
  hoverProcs=@($ps | Where-Object {$_.Name -eq 'powershell.exe' -and $_.CommandLine -match 'hover\.ps1'}).Count
  activityShells=@($ps | Where-Object {$_.Name -eq 'powershell.exe' -and $_.CommandLine -match 'Set-Location @@DIRRE@@'}).Count
  claudeProcs=@($ps | Where-Object {$_.Name -eq 'claude.exe'}).Count
  typer=$(J 'typer')
  hover=$(J 'hover')
  historyAge=$(try { $now-[DateTimeOffset]::new((Get-Item $h).LastWriteTimeUtc).ToUnixTimeSeconds() } catch { -1 })
  tasks=@(cmd /c 'schtasks /Query /FO CSV /NH 2>nul' | Where-Object {$_ -match 'ActivityTyper|HoverKeepAlive|KeepAliveWatchdog'} | ForEach-Object { ($_ -split '","')[0].Trim('"').Trim('\') + ':' + ($_ -split '","')[2].Trim('"') })
  watchdogLog=$(try { (Get-Content "$d\watchdog.log" -Tail 1) } catch { '' })
} | ConvertTo-Json -Compress -Depth 4
