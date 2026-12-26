Start-ScheduledTask PoliteClose -ea 0; Start-Sleep 12
$n='Arc','brave','chrome','comet','DuckDuckGo','ecosiabrowser','epic','falkon','firefox','Maxthon','min','msedge','opera','palemoon','qutebrowser','seamonkey','thorium','vivaldi','waterfox','zen','iexplore','browser','tor'
$n+=@(Import-Csv C:\browsers\status.csv | %{ [IO.Path]::GetFileNameWithoutExtension($_.Exe) })
foreach($i in 1..4){ $p=@(Get-Process | ?{ $n -contains $_.Name }); if(-not $p){ break }; $p | Stop-Process -Force -ea 0; Start-Sleep 8 }
"browsers left=$(@(Get-Process | ?{ $n -contains $_.Name }).Count)"

& C:\browsers\tidy.ps1
