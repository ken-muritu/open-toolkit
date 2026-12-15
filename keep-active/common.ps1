$d='@@DIR@@'
function Ctl { try { $c=Get-Content "$d\control.json" -Raw | ConvertFrom-Json; if(-not $c.mode){throw 'x'}; return $c } catch { return [pscustomobject]@{mode='run';rotateMinutes=30} } }
function Stopped { return ((Test-Path "$d\STOP") -or ((Ctl).mode -eq 'stop')) }
function Beat($state,$detail){ try { [pscustomobject]@{script=$script:Name;pid=$PID;ts=[DateTimeOffset]::UtcNow.ToUnixTimeSeconds();state=$state;detail="$detail"} | ConvertTo-Json -Compress | Set-Content "$d\hb-$($script:Name).json" -Encoding ascii } catch {} }
function Log($m){ try { Add-Content "$d\$($script:Name).log" "$(Get-Date -Format 'MM-dd HH:mm:ss') $m"; if((Get-Item "$d\$($script:Name).log").Length -gt 400KB){ Get-Content "$d\$($script:Name).log" -Tail 500 | Set-Content "$d\$($script:Name).log" } } catch {} }
