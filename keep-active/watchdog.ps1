$d='@@DIR@@'; $script:Name='watchdog'
. "$d\common.ps1"
if(Stopped){ exit }
if((Ctl).mode -eq 'pause'){ exit }
$now=[DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
foreach($x in @(@('typer','ActivityTyper',240),@('hover','HoverKeepAlive',120))){
  $nm=$x[0]; $procs=@(Get-CimInstance Win32_Process | Where-Object {$_.Name -eq 'powershell.exe' -and $_.CommandLine -match "$nm\.ps1"})
  $hb=$null; try { $hb=Get-Content "$d\hb-$nm.json" -Raw | ConvertFrom-Json } catch {}
  $age= if($hb){ $now-[int64]$hb.ts } else { 99999 }
  if($procs.Count -eq 0 -or $age -gt $x[2]){
    foreach($p in $procs){ Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue }
    Log "restart $nm (procs=$($procs.Count) hb-age=$age)"; cmd /c "schtasks /Run /TN $($x[1])" | Out-Null
  }
}
