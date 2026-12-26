$h=@(Get-Content C:\fleet\hosts.txt | ?{ $_ } | %{ $n,$ip=$_ -split ' '; $c=New-Object Net.Sockets.TcpClient; [pscustomobject]@{Name=$n;Ip=$ip;C=$c;T=$c.ConnectAsync($ip,22)} })
Start-Sleep 5
$h | %{ $ok=$_.T.Status -eq 'RanToCompletion'; '{0,-8} {1,-16} {2}' -f $_.Name,$_.Ip,$(if($ok){'online'}else{'OFFLINE'}); $_.C.Close() }
"$(@($h | ?{ $_.T.Status -eq 'RanToCompletion' }).Count)/$($h.Count) online"
