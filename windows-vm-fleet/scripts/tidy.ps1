# reset "crashed" flags so browsers do not offer to restore after close-all
$roots="$env:LOCALAPPDATA","$env:APPDATA",'C:\browsers'; $u=New-Object Text.UTF8Encoding $false
foreach($f in Get-ChildItem $roots -Recurse -Depth 8 -Filter 'Preferences' -File -Force -ea 0){ $t=[IO.File]::ReadAllText($f.FullName); $n=$t -replace '"exit_type":"[A-Za-z]+"','"exit_type":"Normal"' -replace '"exited_cleanly":false','"exited_cleanly":true'; if($n -ne $t){ [IO.File]::WriteAllText($f.FullName,$n,$u) } }
foreach($f in Get-ChildItem $roots -Recurse -Depth 6 -Filter 'Local State' -File -Force -ea 0){ $t=[IO.File]::ReadAllText($f.FullName); $n=$t -replace '"exited_cleanly":false','"exited_cleanly":true'; if($n -ne $t){ [IO.File]::WriteAllText($f.FullName,$n,$u) } }
Remove-Item "$env:LOCALAPPDATA\falkon\profiles\*\session.dat","$env:APPDATA\falkon\profiles\*\session.dat" -Force -ea 0
