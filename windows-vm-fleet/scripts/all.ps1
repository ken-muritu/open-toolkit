# all 'cmd'      run on every VM, show each result
# all            prompt mode: every line you type runs on every VM
# all -d 'cmd'   run in each VM's signed-in desktop (apps are visible), don't wait
# all -on vm3,vm4 'cmd'
# all -pending   commands still waiting for a VM that could not be reached
# A VM that cannot be reached keeps its commands queued; this machine retries every minute.
[CmdletBinding(PositionalBinding=$false)]
param([switch]$d,[switch]$flush,[switch]$pending,[string[]]$on,[Parameter(ValueFromRemainingArguments=$true)][string[]]$cmd)
$hosts = @(Get-Content C:\fleet\hosts.txt | ?{ $_ } | %{ $n,$ip = $_ -split ' '; [pscustomobject]@{Name=$n;Ip=$ip} })
if($on){ $on = $on -split ','; $hosts = @($hosts | ?{ $on -contains $_.Name }) }
$user = if($env:FLEET_USER){$env:FLEET_USER}else{'fleetadmin'}
$q='C:\fleet\queue'
function Payload($text,$desk){
  $pre="`$ProgressPreference='SilentlyContinue'; New-Item -ItemType Directory C:\fleet -Force | Out-Null; "
  if($desk){
    $b=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($text))
    # no signed-in desktop yet (just rebooted): exit 75 so the command stays queued
    $pre+="if(-not (Get-Process explorer -ea 0)){ exit 75 }; "
    $text="`$s=Get-Date -f yyyyMMdd-HHmmssfff; `$f=`"C:\fleet\job-`$s.ps1`"; [IO.File]::WriteAllText(`$f,[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('$b'))); `$a=New-ScheduledTaskAction -Execute powershell -Argument `"-WindowStyle Hidden -ExecutionPolicy Bypass -Command `"`"& '`$f' *> '`$f.log'`"`"`"; Register-ScheduledTask FleetJob -Action `$a -Principal (New-ScheduledTaskPrincipal -UserId `$env:USERNAME -LogonType Interactive -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -MultipleInstances Parallel) -Force | Out-Null; Start-ScheduledTask FleetJob; `"started, log `$f.log`""
  }
  [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes("$pre'FLEET-START'; $text"))
}
function Start-Remote($h,$enc){
  $o="$env:TEMP\fleet-$PID-$($h.Name)"
  $p=Start-Process ssh.exe -NoNewWindow -PassThru -RedirectStandardOutput "$o.out" -RedirectStandardError "$o.err" -ArgumentList "-n -i C:\fleet\id -o BatchMode=yes -o ConnectTimeout=20 -o ConnectionAttempts=3 -o ServerAliveInterval=30 -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=C:\fleet\known_hosts -o LogLevel=ERROR $user@$($h.Ip) powershell -NoProfile -OutputFormat Text -EncodedCommand $enc"
  $null=$p.Handle
  [pscustomobject]@{H=$h;P=$p;O=$o}
}
function Wait-Remote($r){
  $null=$r.P.WaitForExit()
  $out=@(Get-Content "$($r.O).out","$($r.O).err" -ea 0 | ?{ $_ -notmatch '^#< CLIXML|^<Objs ' })
  Remove-Item "$($r.O).out","$($r.O).err" -ea 0
  [pscustomobject]@{Code=$r.P.ExitCode; Started=($out -contains 'FLEET-START'); Out=@($out | ?{ $_ -ne 'FLEET-START' })}
}
function Queue($name,$text,$desk){
  New-Item -ItemType Directory "$q\$name" -Force | Out-Null
  $f="$q\$name\$(Get-Date -f yyyyMMdd-HHmmssfff)-$(if($desk){'desk'}else{'cmd'})"
  [IO.File]::WriteAllText($f,$text)
}
function Send($text){
  $run=@()
  foreach($h in $hosts){
    if(Get-ChildItem "$q\$($h.Name)" -File -ea 0){ Queue $h.Name $text $d; Write-Host "== $($h.Name): earlier commands still waiting, queued behind them" -ForegroundColor Yellow }
    else { $run+=Start-Remote $h (Payload $text $d) }
  }
  $ok=0
  foreach($r in $run){
    $x=Wait-Remote $r
    if(-not $x.Started -and $x.Code -in 75,255){
      Queue $r.H.Name $text $d
      Write-Host "== $($r.H.Name): $(if($x.Code -eq 75){'not signed in yet'}else{'unreachable'}), queued" -ForegroundColor Yellow
      $x.Out; continue
    }
    if($x.Code -eq 0){ $ok++ }
    Write-Host "== $($r.H.Name) (exit $($x.Code))" -ForegroundColor $(if($x.Code){'Red'}else{'Cyan'})
    $x.Out
    if($x.Code -eq 255){ Write-Host "   connection dropped while running; not sent again" -ForegroundColor Red }
  }
  Write-Host "$ok/$($hosts.Count) succeeded" -ForegroundColor Green
}
function Flush {
  foreach($h in $hosts){
    if(-not (Get-ChildItem "$q\$($h.Name)" -File -ea 0)){ continue }
    $t=New-Object Net.Sockets.TcpClient
    $up=$t.ConnectAsync($h.Ip,22).Wait(4000); $t.Close()
    if(-not $up){ continue }
    foreach($f in @(Get-ChildItem "$q\$($h.Name)" -File -ea 0 | sort Name)){
      $x=Wait-Remote (Start-Remote $h (Payload ([IO.File]::ReadAllText($f.FullName)) ($f.Name -like '*-desk')))
      if(-not $x.Started -and $x.Code -in 75,255){ break }
      Add-Content C:\fleet\delivered.log (@("$(Get-Date -f s) $($h.Name) $($f.Name) exit=$($x.Code)") + $x.Out)
      Remove-Item $f.FullName
    }
  }
}
if($flush){ Flush; return }
if($pending){ Get-ChildItem $q -Recurse -File -ea 0 | %{ "$($_.Directory.Name)  $($_.Name)  $([IO.File]::ReadAllText($_.FullName))" }; return }
if($cmd){ Send ($cmd -join ' ') }
else { while($true){ $line = Read-Host 'all'; if($line -in 'exit','quit'){ break }; if($line){ Send $line } } }
