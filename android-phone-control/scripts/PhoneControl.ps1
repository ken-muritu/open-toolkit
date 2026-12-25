# Phone Control: one-click mirror + control of an Android phone (scrcpy + adb).
# On launch it finds the phone (cable first, then USB-tether / hotspot network) and opens its screen.
# Wi-Fi control needs the cable once after each phone restart; the panel arms it automatically.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

# One panel at a time.
$mutex = New-Object Threading.Mutex($false, 'Local\PhoneControlPanel')
if (-not $mutex.WaitOne(0)) { exit }

# scrcpy sits next to this script (install.ps1 puts it there); use its bundled adb so server versions match.
$Dir    = $PSScriptRoot
$Scrcpy = Get-ChildItem -Path $Dir -Filter scrcpy.exe -Recurse -Depth 1 -ErrorAction SilentlyContinue |
          Select-Object -First 1 -ExpandProperty FullName
if (-not $Scrcpy) { [void][Windows.Forms.MessageBox]::Show("scrcpy.exe not found under $Dir. Run install.ps1 first.", 'Phone Control'); exit 1 }
$Adb    = Join-Path (Split-Path $Scrcpy) 'adb.exe'
$Log    = Join-Path $env:TEMP 'phone-control-scrcpy.log'
$Port   = 5555
$Title  = if ($env:PHONE_CONTROL_TITLE) { $env:PHONE_CONTROL_TITLE } else { 'Phone' }
# Light settings so the phone stays cooler.
$Mirror = @('--max-size=1024', '--max-fps=30', '--video-bit-rate=4M', "--window-title=`"$Title`"")
$script:proc = $null
$script:serial = $null

# Where the phone's sound plays: 'pc' (scrcpy forwards it) or 'phone' (--no-audio). Remembered between launches.
# Android 11-12 can only do one or the other; Android 13+ could also use --audio-dup for both.
$Settings = Join-Path $env:APPDATA 'PhoneControl\settings.json'
function Get-Sound { try { (Get-Content $Settings -Raw | ConvertFrom-Json).sound } catch { 'pc' } }
function Save-Sound([string]$where) {
  New-Item -ItemType Directory -Force (Split-Path $Settings) | Out-Null
  @{ sound = $where } | ConvertTo-Json | Set-Content $Settings -Encoding utf8
}
$script:sound = if ((Get-Sound) -eq 'phone') { 'phone' } else { 'pc' }

function Invoke-Adb([string[]]$a) { (& $Adb @a 2>&1 | Out-String).Trim() }

function Get-Devices {
  (Invoke-Adb @('devices')) -split "`r?`n" | Select-Object -Skip 1 | Where-Object { $_ -match "`t" } |
    ForEach-Object { $s, $st = $_ -split "`t"; [pscustomobject]@{ Serial = $s; State = $st.Trim(); Wifi = $s -match ':' } }
}

# The phone is the default gateway on its hotspot (Wi-Fi) and its USB tether (RNDIS) networks.
# Read from the route table (Get-NetIPConfiguration takes ~12 s on this laptop). USB tether first.
function Get-PhoneIPs([switch]$TetherOnly) {
  $up = @{}; Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object Status -eq 'Up' | ForEach-Object { $up[$_.ifIndex] = $_ }
  @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
    Where-Object { $a = $up[$_.ifIndex]; $a -and ($a.InterfaceDescription -match 'NDIS' -or (-not $TetherOnly -and $a.Name -eq 'Wi-Fi')) } |
    Sort-Object { if ($up[$_.ifIndex].InterfaceDescription -match 'NDIS') { 0 } else { 1 } } |
    ForEach-Object { $_.NextHop } | Select-Object -Unique)
}

function Set-Status([string]$t) { $status.Text = $t; [Windows.Forms.Application]::DoEvents() }

function Test-MirrorOpen { $script:proc -and -not $script:proc.HasExited }

# Open the window at the phone's real-world size: phone pixels / phone DPI = mm, times the monitor's px per mm
# (monitor size from EDID). Falls back to scrcpy's own sizing if either side is unknown. Window stays resizable.
$script:lifeSize = $null
function Get-LifeSizeArgs([string]$serial) {
  if ($null -ne $script:lifeSize) { return $script:lifeSize }
  $script:lifeSize = @()
  try {
    $mon = Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorBasicDisplayParams -ErrorAction Stop | Select-Object -First 1
    $scr = [Windows.Forms.Screen]::PrimaryScreen.Bounds
    if (-not $mon.MaxHorizontalImageSize -or -not $mon.MaxVerticalImageSize) { return $script:lifeSize }
    $pxPerMmX = $scr.Width / ($mon.MaxHorizontalImageSize * 10); $pxPerMmY = $scr.Height / ($mon.MaxVerticalImageSize * 10)
    if ((Invoke-Adb @('-s', $serial, 'shell', 'wm size')) -notmatch '(\d+)x(\d+)') { return $script:lifeSize }
    $w = [int]$Matches[1]; $h = [int]$Matches[2]
    # Parse on the PC: Windows PowerShell mangles quotes inside native-command arguments.
    $dpi = Invoke-Adb @('-s', $serial, 'shell', 'dumpsys', 'display')
    if ($dpi -notmatch '([\d.]+) x ([\d.]+) dpi') { return $script:lifeSize }
    $W = [math]::Round($w / [double]$Matches[1] * 25.4 * $pxPerMmX)
    $H = [math]::Round($h / [double]$Matches[2] * 25.4 * $pxPerMmY)
    if ($W -gt 100 -and $H -gt 100) { $script:lifeSize = @("--window-width=$W", "--window-height=$H") }
  } catch { }
  return $script:lifeSize
}

function Start-Mirror([string]$serial) {
  if (Test-MirrorOpen) { Set-Status 'The phone window is already open.'; return $true }
  $how = if ($serial -notmatch ':') { 'the cable' }
         elseif ((Get-PhoneIPs -TetherOnly) -contains ($serial -split ':')[0]) { 'the cable (USB tether)' }
         else { "Wi-Fi ($(($serial -split ':')[0]))" }
  Set-Status "Opening the phone screen over $how..."
  $script:serial = $serial
  $args2 = @("--serial=$serial") + $Mirror + @(Get-LifeSizeArgs $serial) + $(if ($script:sound -eq 'phone') { @('--no-audio') } else { @() })
  $script:proc = Start-Process -FilePath $Scrcpy -ArgumentList $args2 `
    -WorkingDirectory (Split-Path $Scrcpy) -NoNewWindow -RedirectStandardError $Log -PassThru
  # scrcpy exits within a few seconds when it cannot connect; wait for its window instead.
  for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Milliseconds 300; [Windows.Forms.Application]::DoEvents()
    if ($script:proc.HasExited) {
      $err = (Get-Content $Log -ErrorAction SilentlyContinue | Where-Object { $_ -match 'ERROR' } | Select-Object -Last 1)
      Set-Status "Could not open the screen. $err"; return $false
    }
    $script:proc.Refresh()
    if ($script:proc.MainWindowTitle -eq $Title) { Set-Status "Connected over $how. Close the phone window to stop."; return $true }
  }
  Set-Status 'Connected; the phone window is opening.'; return $true
}

# Make sure Wi-Fi control is listening while the cable is in, so unplugging later keeps working.
function Enable-WifiControl($usb) {
  foreach ($ip in Get-PhoneIPs) {
    if ((Invoke-Adb @('connect', "${ip}:$Port")) -match 'connected to') { return }
  }
  Set-Status 'Turning on Wi-Fi control...'
  Invoke-Adb @('-s', $usb.Serial, 'tcpip', "$Port") | Out-Null
  Start-Sleep 3
  Invoke-Adb @('-s', $usb.Serial, 'wait-for-device') | Out-Null
  foreach ($ip in Get-PhoneIPs) { Invoke-Adb @('connect', "${ip}:$Port") | Out-Null }
}

function Connect-Cable {
  $usb = @(Get-Devices | Where-Object { -not $_.Wifi })
  $ok  = $usb | Where-Object State -eq 'device' | Select-Object -First 1
  if ($ok) {
    if (-not (Test-MirrorOpen)) { Enable-WifiControl $ok }
    return (Start-Mirror $ok.Serial)
  }
  if ($usb | Where-Object State -eq 'unauthorized') { Set-Status 'Unlock the phone and tap Allow on "Allow USB debugging?", then click Connect by cable.'; return $false }
  if ($usb | Where-Object State -eq 'offline') {
    Invoke-Adb @('reconnect', 'offline') | Out-Null; Start-Sleep 3
    $ok = Get-Devices | Where-Object { -not $_.Wifi -and $_.State -eq 'device' } | Select-Object -First 1
    if ($ok) { return (Start-Mirror $ok.Serial) }
  }
  # Once Wi-Fi control is on, Android stops answering on the cable itself; the USB tether network still runs over it.
  $tether = Get-PhoneIPs -TetherOnly | Select-Object -First 1
  if ($tether -and ((Invoke-Adb @('connect', "${tether}:$Port")) -match 'connected to')) { return (Start-Mirror "${tether}:$Port") }
  Set-Status 'No phone on the cable. Check USB debugging is on, replug, then click again.'; return $false
}

function Connect-WiFi {
  # Drop dead network entries, then try every phone address the laptop can see.
  Get-Devices | Where-Object { $_.Wifi -and $_.State -ne 'device' } | ForEach-Object { Invoke-Adb @('disconnect', $_.Serial) | Out-Null }
  $ips = Get-PhoneIPs
  if (-not $ips) { Set-Status 'The laptop is not on the phone hotspot or USB tether.'; return $false }
  foreach ($ip in $ips) {
    Set-Status "Looking for the phone at $ip..."
    if ((Invoke-Adb @('connect', "${ip}:$Port")) -match 'connected to') { return (Start-Mirror "${ip}:$Port") }
  }
  $usb = Get-Devices | Where-Object { -not $_.Wifi -and $_.State -eq 'device' } | Select-Object -First 1
  if ($usb) {
    Enable-WifiControl $usb
    $net = Get-Devices | Where-Object { $_.Wifi -and $_.State -eq 'device' } | Select-Object -First 1
    if ($net) { return (Start-Mirror $net.Serial) }
  }
  Set-Status 'Wi-Fi control is off (the phone restarted). Plug in the cable and click Connect by cable once.'; return $false
}

function Connect-Auto {
  Set-Status 'Looking for the phone...'
  Invoke-Adb @('start-server') | Out-Null
  if (Get-Devices | Where-Object { -not $_.Wifi -and $_.State -ne 'unauthorized' }) { if (Connect-Cable) { return } }
  elseif (Get-Devices | Where-Object { -not $_.Wifi -and $_.State -eq 'unauthorized' }) { [void](Connect-Cable); return }
  [void](Connect-WiFi)
}

function Reset-Adb {
  Set-Status 'Restarting the phone connection...'
  Invoke-Adb @('kill-server') | Out-Null; Invoke-Adb @('start-server') | Out-Null
  Start-Sleep 2
  foreach ($ip in Get-PhoneIPs) { Invoke-Adb @('connect', "${ip}:$Port") | Out-Null }
  $d = @(Get-Devices)
  $c = @($d | Where-Object { -not $_.Wifi -and $_.State -eq 'device' }).Count
  $w = @($d | Where-Object { $_.Wifi -and $_.State -eq 'device' }).Count
  $u = @($d | Where-Object State -eq 'unauthorized').Count
  Set-Status ("Cable: $(if ($c) { 'ready' } elseif ($u) { 'tap Allow on the phone' } else { 'not found' })   " +
              "Wi-Fi: $(if ($w) { 'ready' } else { 'not available' })")
}

function Invoke-Safely([scriptblock]$sb) {
  $form.UseWaitCursor = $true
  try { & $sb } catch { Set-Status "Something went wrong: $($_.Exception.Message)" }
  finally { $form.UseWaitCursor = $false }
}

$form = New-Object Windows.Forms.Form -Property @{
  Text = 'Phone Control'; ClientSize = New-Object Drawing.Size(360, 290); StartPosition = 'CenterScreen'
  FormBorderStyle = 'FixedDialog'; MaximizeBox = $false; Font = New-Object Drawing.Font('Segoe UI', 10); TopMost = $true
  Icon = [Drawing.Icon]::ExtractAssociatedIcon($Scrcpy)
}
function Add-Button($text, $y, $action) {
  $b = New-Object Windows.Forms.Button -Property @{ Text = $text; Location = New-Object Drawing.Point(18, $y); Size = New-Object Drawing.Size(324, 38) }
  $b.Tag = $action; $b.Add_Click({ Invoke-Safely $this.Tag; Show-Panel }); $form.Controls.Add($b)
}
Add-Button 'Connect by cable'          14 { [void](Connect-Cable) }
Add-Button 'Connect by Wi-Fi'          58 { [void](Connect-WiFi) }
Add-Button 'Check / fix the connection' 102 { Reset-Adb }
# Sound output choice.
function Set-SoundOutput([string]$where) {
  if ($where -eq $script:sound) { return }
  $script:sound = $where; Save-Sound $where
  if ((Test-MirrorOpen) -and $script:serial) {
    # scrcpy picks audio at start-up, so reopen the window with the new setting.
    Stop-Process -Id $script:proc.Id -ErrorAction SilentlyContinue; $script:proc.WaitForExit(3000) | Out-Null
    [void](Start-Mirror $script:serial)
  }
  Show-Panel
  Set-Status "Phone sound now plays on the $(if ($where -eq 'pc') { 'PC' } else { 'phone' })."
}
$sound = New-Object Windows.Forms.GroupBox -Property @{ Text = 'Phone sound plays on'; Location = New-Object Drawing.Point(18, 146); Size = New-Object Drawing.Size(324, 52) }
$rbPc    = New-Object Windows.Forms.RadioButton -Property @{ Text = 'This PC';   Location = New-Object Drawing.Point(14, 20); AutoSize = $true; Checked = ($script:sound -eq 'pc') }
$rbPhone = New-Object Windows.Forms.RadioButton -Property @{ Text = 'The phone'; Location = New-Object Drawing.Point(150, 20); AutoSize = $true; Checked = ($script:sound -eq 'phone') }
$rbPc.Add_CheckedChanged({    if ($this.Checked) { Invoke-Safely { Set-SoundOutput 'pc' } } })
$rbPhone.Add_CheckedChanged({ if ($this.Checked) { Invoke-Safely { Set-SoundOutput 'phone' } } })
$sound.Controls.AddRange(@($rbPc, $rbPhone)); $form.Controls.Add($sound)
$status = New-Object Windows.Forms.Label -Property @{ Location = New-Object Drawing.Point(18, 208); Size = New-Object Drawing.Size(324, 72); Text = '' }
$form.Controls.Add($status)
function Show-Panel { $form.WindowState = 'Normal'; $form.Activate() }
$form.Add_Shown({ Show-Panel; Invoke-Safely { Connect-Auto }; Show-Panel })
[void]$form.ShowDialog()
$mutex.ReleaseMutex()
