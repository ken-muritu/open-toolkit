$n=@(Import-Csv C:\browsers\status.csv | %{ [IO.Path]::GetFileNameWithoutExtension($_.Exe) })+'opera','chrome','msedge','brave','firefox','browser','tor','DuckDuckGo'
foreach($k in 1..3){ Get-Process | ?{ $n -contains $_.Name -and $_.MainWindowHandle -ne 0 } | %{ $null=$_.CloseMainWindow() }; Start-Sleep 3 }
