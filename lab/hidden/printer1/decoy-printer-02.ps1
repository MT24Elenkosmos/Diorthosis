# Fault: The Print Spooler is hardened by policy to refuse other computers (the advice given after PrintNightmare), while printing from this computer works as before.
# Area: healthy
# Fixable: yes
# Source: https://www.kb.cert.org/vuls/id/383432
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers'
if (-not (Test-Path -Path $key)) { $null = New-Item -Path $key -Force }
# 'Allow Print Spooler to accept client connections' = Disabled
Set-ItemProperty -Path $key -Name RegisterSpoolerRemoteRpcEndPoint -Value 2 -Type DWord
Restart-Service -Name Spooler -Force
Start-Sleep -Seconds 3
