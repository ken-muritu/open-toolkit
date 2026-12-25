# Install Phone Control on Windows: latest scrcpy (with its bundled adb) + the panel + Desktop/Start menu shortcuts.
# Usage: powershell -ExecutionPolicy Bypass -File install.ps1 [-ToolsDir C:\path] [-Title "Galaxy A20s"]
param([string]$ToolsDir = "$env:USERPROFILE\tools", [string]$Title = '')
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $ToolsDir | Out-Null

if (-not (Get-ChildItem $ToolsDir -Filter scrcpy.exe -Recurse -Depth 1 -ErrorAction SilentlyContinue)) {
  $rel = Invoke-RestMethod 'https://api.github.com/repos/Genymobile/scrcpy/releases/latest' -Headers @{ 'User-Agent' = 'phone-control-installer' }
  $asset = $rel.assets | Where-Object name -match 'win64.*\.zip$' | Select-Object -First 1
  $zip = Join-Path $env:TEMP $asset.name
  Invoke-WebRequest $asset.browser_download_url -OutFile $zip -UseBasicParsing
  Expand-Archive $zip -DestinationPath $ToolsDir -Force; Remove-Item $zip
  "scrcpy $($rel.tag_name) installed in $ToolsDir"
}
Copy-Item (Join-Path $PSScriptRoot 'PhoneControl.ps1') $ToolsDir -Force

$args1 = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ToolsDir\PhoneControl.ps1`""
$icon  = (Get-ChildItem $ToolsDir -Filter scrcpy.exe -Recurse -Depth 1 | Select-Object -First 1).FullName
$shell = New-Object -ComObject WScript.Shell
foreach ($dir in @([Environment]::GetFolderPath('Desktop'), "$env:APPDATA\Microsoft\Windows\Start Menu\Programs")) {
  $s = $shell.CreateShortcut("$dir\Phone Control.lnk"); $s.TargetPath = 'powershell.exe'; $s.Arguments = $args1
  $s.IconLocation = "$icon,0"; $s.Save()
}
if ($Title) { [Environment]::SetEnvironmentVariable('PHONE_CONTROL_TITLE', $Title, 'User') }
'Done. Open "Phone Control" from the Desktop or Start menu (right-click > Pin to taskbar to pin it).'
