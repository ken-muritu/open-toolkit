param([string]$Only="")
$ErrorActionPreference='Continue'; $root='C:\browsers'; New-Item -ItemType Directory -Force $root | Out-Null
function Log($m){ Add-Content "$root\run.log" ("{0:HH:mm:ss} {1}" -f (Get-Date),$m) }
try{ $max=(Get-PartitionSupportedSize -DriveLetter C).SizeMax; if($max -gt (Get-Partition -DriveLetter C).Size+1GB){ Resize-Partition -DriveLetter C -Size $max -ErrorAction Stop; Log "C: extended" } }catch{ Log "extend failed: $_" }
# name | winget id | exe patterns (;) | kind: c=chromium f=firefox o=other | install location
$list=@'
Brave|Brave.Brave|BraveSoftware\Brave-Browser\Application\brave.exe|c|
Brave Beta|Brave.Brave.Beta|BraveSoftware\Brave-Browser-Beta\Application\brave.exe|c|
Brave Nightly|Brave.Brave.Nightly|BraveSoftware\Brave-Browser-Nightly\Application\brave.exe|c|
Chrome|Google.Chrome|Google\Chrome\Application\chrome.exe|c|
Chrome Beta|Google.Chrome.Beta|Google\Chrome Beta\Application\chrome.exe|c|
Chrome Dev|Google.Chrome.Dev|Google\Chrome Dev\Application\chrome.exe|c|
Chrome Canary|Google.Chrome.Canary|Google\Chrome SxS\Application\chrome.exe|c|
Edge|Microsoft.Edge|Microsoft\Edge\Application\msedge.exe|c|
Edge Beta|Microsoft.Edge.Beta|Microsoft\Edge Beta\Application\msedge.exe|c|
Edge Dev|Microsoft.Edge.Dev|Microsoft\Edge Dev\Application\msedge.exe|c|
Edge Canary|Microsoft.Edge.Canary|Microsoft\Edge SxS\Application\msedge.exe|c|
Firefox|Mozilla.Firefox|Mozilla Firefox\firefox.exe|f|
Firefox ESR|Mozilla.Firefox.ESR|C:\browsers\FirefoxESR\firefox.exe|f|C:\browsers\FirefoxESR
Firefox Developer|Mozilla.Firefox.DeveloperEdition|Firefox Developer Edition\firefox.exe|f|
Opera|Opera.Opera|Opera\opera.exe;Programs\Opera\opera.exe|c|
Opera Beta|Opera.Opera.Beta|Opera beta\opera.exe;Programs\Opera beta\opera.exe|c|
Opera GX|Opera.OperaGX|Opera GX\opera.exe;Programs\Opera GX\opera.exe|c|
Opera Air|Opera.OperaAir|Opera Air\opera.exe;Programs\Opera Air\opera.exe|c|
Vivaldi|Vivaldi.Vivaldi|Vivaldi\Application\vivaldi.exe|c|
Vivaldi Snapshot|Vivaldi.Vivaldi.Snapshot|C:\browsers\VivaldiSnapshot\Application\vivaldi.exe|c|C:\browsers\VivaldiSnapshot
LibreWolf|LibreWolf.LibreWolf|LibreWolf\librewolf.exe|f|
Waterfox|Waterfox.Waterfox|Waterfox\waterfox.exe|f|
Floorp|Ablaze.Floorp|Ablaze Floorp\floorp.exe;Floorp\floorp.exe|f|
Zen|Zen-Team.Zen-Browser|Zen Browser\zen.exe|f|
Pale Moon|MoonchildProductions.PaleMoon|Pale Moon\palemoon.exe|f|
Tor Browser|TorProject.TorBrowser|Tor Browser\Browser\firefox.exe|o|
Mullvad Browser|MullvadVPN.MullvadBrowser|Mullvad Browser\Release\mullvadbrowser.exe;Mullvad\MullvadBrowser\Release\mullvadbrowser.exe;Mullvad Browser\mullvadbrowser.exe|o|
Chromium|Hibbiki.Chromium|Chromium\Application\chrome.exe|c|
Ungoogled Chromium|eloston.ungoogled-chromium|Chromium\Application\chrome.exe|c|
Thorium|Alex313031.Thorium|Thorium\Application\thorium.exe|c|
Yandex|Yandex.Browser|Yandex\YandexBrowser\Application\browser.exe|c|
Maxthon|Maxthon.Maxthon|Maxthon\Application\Maxthon.exe|c|
Cent|CentStudio.CentBrowser|CentBrowser\Application\chrome.exe|c|
SRWare Iron|SRWare.Iron|SRWare Iron (64-Bit)\chrome.exe;SRWare Iron (64-Bit)\iron.exe|c|
Comet|Perplexity.Comet|Perplexity\Comet\Application\comet.exe|c|
Ecosia|Ecosia.EcosiaBrowser|Ecosia\Application\ecosia.exe;EcosiaBrowser\Application\ecosia.exe|c|
DuckDuckGo|DuckDuckGo.DesktopBrowser|DuckDuckGo\DuckDuckGo.exe|o|
Arc|TheBrowserCompany.Arc|Arc\Arc.exe|o|
Falkon|KDE.Falkon|Falkon\falkon.exe|o|
qutebrowser|qutebrowser.qutebrowser|qutebrowser\qutebrowser.exe|o|
'@ -split "`r?`n" | ? {$_} | % { $p=$_ -split '\|'; [pscustomobject]@{Name=$p[0];Id=$p[1];Pat=$p[2];Kind=$p[3];Loc=$p[4];Exe=$null;Install='';Version='';Test='';Detail=''} }
if($Only){ $list=$list | ? { ($Only -split ',') -contains $_.Name } }
$roots=@($env:ProgramFiles,${env:ProgramFiles(x86)},$env:LOCALAPPDATA,"$env:LOCALAPPDATA\Programs",$env:APPDATA,"$env:USERPROFILE\Desktop",$env:USERPROFILE)
function Find($b){ foreach($pat in $b.Pat -split ';'){ if($pat -like '?:\*'){ if(Test-Path $pat){return $pat} } else { foreach($r in $roots){ if(Test-Path "$r\$pat"){ return "$r\$pat" } } } } }
function Reg(){ foreach($h in 'HKLM:\SOFTWARE\Clients\StartMenuInternet','HKCU:\SOFTWARE\Clients\StartMenuInternet'){ Get-ChildItem $h -ea 0 | % { $c=(Get-ItemProperty "$($_.PSPath)\shell\open\command" -ea 0).'(default)'; if($c){ $c.Trim() -replace '^"([^"]+)".*$','$1' } } } }
$wg=(Get-Command winget -ea 0).Source; if(-not $wg){ $wg=(Get-ChildItem "$env:ProgramFiles\WindowsApps\Microsoft.DesktopAppInstaller*\winget.exe" | Select-Object -Last 1).FullName }
function Save(){ $list | Select-Object Name,Id,Install,Version,Test,Detail,Exe | Export-Csv "$root\status.csv" -NoTypeInformation }
Log "start, winget=$wg"
foreach($b in $list){
  $b.Exe=Find $b
  if($b.Exe){ $b.Install='present'; Save; continue }
  $before=@(Reg); Log "installing $($b.Name)"
  $a="install -e --id $($b.Id) --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity"; if($b.Loc){ $a+=" --location `"$($b.Loc)`"" }
  try{
    $p=Start-Process $wg -ArgumentList $a -PassThru -WindowStyle Hidden -RedirectStandardOutput "$root\wg-$($b.Id).txt" -ErrorAction Stop; $null=$p.Handle
    $done=$p.WaitForExit(600000); if(-not $done){ taskkill /T /F /PID $p.Id | Out-Null }
    $code=if($done){ "exit {0:X8}" -f $p.ExitCode } else {'timeout 10m'}
  }catch{ $code="start failed: $_" }
  Start-Sleep 5; $b.Exe=Find $b
  if(-not $b.Exe){ $b.Exe=@(Reg) | ? { $before -notcontains $_ -and (Test-Path $_) } | Select-Object -First 1 }
  if($b.Exe){ $b.Install='installed' } else { $b.Install='FAILED'; $b.Detail="$code " + ((Get-Content "$root\wg-$($b.Id).txt" -ea 0 | ? { $_ -match '[a-z]{4}' } | Select-Object -Last 2) -join ' ') }
  Log "$($b.Name): $($b.Install) $code"; Save
}
# e2e: each browser must request a tagged page from a local server
$hits="$root\hits.log"; Remove-Item $hits -ea 0
@'
$l=New-Object Net.HttpListener; $l.Prefixes.Add('http://127.0.0.1:8765/'); $l.Start()
while($true){ $c=$l.GetContext(); Add-Content C:\browsers\hits.log ($c.Request.RawUrl+' | '+$c.Request.UserAgent); $t=[Text.Encoding]::UTF8.GetBytes('<title>browser test</title><h1>ok</h1>'); $c.Response.ContentType='text/html'; $c.Response.OutputStream.Write($t,0,$t.Length); $c.Response.Close() }
'@ | Set-Content "$root\server.ps1"
$srv=Start-Process powershell -WindowStyle Hidden -PassThru -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File $root\server.ps1"; Start-Sleep 3
$i=0
foreach($b in $list){
  if(-not $b.Exe){ $b.Test='not run'; continue }
  $i++; $tag="t$i"; $url="http://127.0.0.1:8765/$tag"; $prof="$root\prof\$tag"; New-Item -ItemType Directory -Force $prof | Out-Null
  $b.Version=(Get-Item $b.Exe).VersionInfo.ProductVersion
  $old=@(Get-Process | % Id)
  $a=switch($b.Kind){ 'c' {"--user-data-dir=`"$prof`" --no-first-run --no-default-browser-check `"$url`""} 'f' {"-no-remote -profile `"$prof`" `"$url`""} default {"`"$url`""} }
  try{ Start-Process $b.Exe -ArgumentList $a -ErrorAction Stop | Out-Null }catch{ $b.Test='FAIL'; $b.Detail="launch: $_"; Save; continue }
  $ok=$false; $n=0; while(-not $ok -and $n -lt 45){ Start-Sleep 2; $n+=2; $ok=[bool](Select-String -Path $hits -SimpleMatch "/$tag " -Quiet -ea 0) }
  $dir=Split-Path $b.Exe
  $new=@(Get-Process | ? { $old -notcontains $_.Id -and $_.Path -and $_.Path.StartsWith($dir,'OrdinalIgnoreCase') })
  if($ok){ $b.Test='PASS' } elseif($new.Count -and ($new | ? MainWindowHandle -ne 0)){ $b.Test='OPENS'; $b.Detail='window opened, no local page request' } else { $b.Test='FAIL'; $b.Detail="no request in ${n}s, processes=$($new.Count)" }
  Log "test $($b.Name): $($b.Test)"; Save
  $new | Stop-Process -Force -ea 0; Start-Sleep 2
}
Stop-Process -Id $srv.Id -Force -ea 0
Save; Log "DONE free=$([math]::Round((Get-Volume -DriveLetter C).SizeRemaining/1GB,1))GB"
