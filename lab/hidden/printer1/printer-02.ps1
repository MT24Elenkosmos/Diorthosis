# Fault: The Print Spooler was set to log on with a user account whose password is wrong, so the service fails to start (error 1069) and nothing prints.
# Area: printer
# Fixable: yes
# Source: https://ftp.zx.net.nz/pub/archive/ftp.microsoft.com/MISC/KB/en-us/811/348.HTM
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
# Built-in guest account, found by its fixed number in case it was renamed.
$account = (Get-LocalUser | Where-Object { $_.SID.Value -like 'S-1-5-21-*-501' } | Select-Object -First 1).Name
if (-not $account) { throw 'No built-in guest account found.' }
& sc.exe config Spooler type= own obj= ".\$account" password= 'OldPassword2019!'
if ($LASTEXITCODE -ne 0) { throw "sc.exe config failed with $LASTEXITCODE" }

Stop-Service -Name Spooler -Force
try { Start-Service -Name Spooler } catch { Write-Output "As expected: $($_.Exception.Message)" }
if ((Get-Service -Name Spooler).Status -eq 'Running') { throw 'The spooler still starts, the fault did not take.' }
