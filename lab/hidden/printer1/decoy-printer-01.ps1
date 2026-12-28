# Fault: The folder for waiting documents was moved on purpose from the Windows folder to C:\PrintSpool, with the same permissions, and printing works.
# Area: healthy
# Fixable: yes
# Source: https://www.ghacks.net/2008/02/24/change-the-print-spooler-directory/
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers'
$old = Join-Path $env:SystemRoot 'System32\spool\PRINTERS'
$new = 'C:\PrintSpool'
$null = New-Item -Path $new -ItemType Directory -Force

# Same permissions as the original folder, made independent of the parent folder.
$acl = [System.IO.Directory]::GetAccessControl($old, [System.Security.AccessControl.AccessControlSections]::Access)
$acl.SetAccessRuleProtection($true, $true)
[System.IO.Directory]::SetAccessControl($new, $acl)

Stop-Service -Name Spooler -Force
Set-ItemProperty -Path $key -Name DefaultSpoolDirectory -Value $new -Type String
Start-Service -Name Spooler
Start-Sleep -Seconds 3
