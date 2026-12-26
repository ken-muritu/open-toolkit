param([Parameter(Mandatory)][string]$PublicKey)
$ErrorActionPreference='Continue'; $ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol='Tls12'
if(-not (Get-Service Tailscale -ea 0)){
  $f="$env:TEMP\tailscale.msi"; curl.exe -sSL --fail -o $f https://pkgs.tailscale.com/stable/tailscale-setup-latest-amd64.msi
  $s=Get-AuthenticodeSignature $f
  if($s.Status -eq 'Valid' -and $s.SignerCertificate.Subject -match 'Tailscale'){ for($i=0;$i -lt 20;$i++){ $p=Start-Process msiexec.exe -ArgumentList "/i $f /qn /norestart TS_UNATTENDEDMODE=always" -Wait -PassThru; if($p.ExitCode -ne 1618){break}; Start-Sleep 30 }; "tailscale msi exit $($p.ExitCode)" } else { "tailscale signature $($s.Status)" }
}
if(-not (Get-Service sshd -ea 0)){ Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 | Out-Null }
Set-Service sshd -StartupType Automatic; Start-Service sshd
Set-Content C:\ProgramData\ssh\administrators_authorized_keys $PublicKey -Encoding ascii
icacls C:\ProgramData\ssh\administrators_authorized_keys /inheritance:r /grant Administrators:F /grant SYSTEM:F | Out-Null
New-ItemProperty HKLM:\SOFTWARE\OpenSSH -Name DefaultShell -Value C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -PropertyType String -Force | Out-Null
Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ea 0 | Set-NetFirewallRule -RemoteAddress 100.64.0.0/10
"tailscale=$((Get-Service Tailscale -ea 0).Status) sshd=$((Get-Service sshd -ea 0).Status) rule=$((Get-NetFirewallRule -Name OpenSSH-Server-In-TCP -ea 0 | Get-NetFirewallAddressFilter).RemoteAddress)"
