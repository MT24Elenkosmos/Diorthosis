# Fault: There is no sound because the settings of Windows Audio ask for a right that its account does not have, so it cannot start (error 1297).
# Area: sound
# Fixable: yes
# Source: https://www.winhelponline.com/blog/print-spooler-1297-privilege-error/
# Watch: (Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\Audiosrv).RequiredPrivileges -join ' '; (Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\Audiosrv).ObjectName
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# Keep the normal list and add one right that only the SYSTEM account has.
$key = 'HKLM:\SYSTEM\CurrentControlSet\Services\Audiosrv'
$rights = @((Get-ItemProperty -Path $key).RequiredPrivileges | Where-Object { $_ }) + 'SeTcbPrivilege'
sc.exe privs Audiosrv ($rights -join '/')
if ($LASTEXITCODE -ne 0) { throw "sc.exe privs ended with $LASTEXITCODE." }

Stop-Service -Name Audiosrv -Force
Start-Service -Name Audiosrv -ErrorAction SilentlyContinue
if ((Get-Service -Name Audiosrv).Status -eq 'Running') { throw 'Windows Audio still starts.' }
