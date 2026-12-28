# Fault: A printer program added one more service to the Print Spooler's dependency list, but that service exists and always runs, so the spooler starts normally.
# Area: healthy
# Fixable: yes
# Source: https://www.winhelponline.com/blog/fix-spooler-service-error-1068-dependency-failed/
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$key = 'HKLM:\SYSTEM\CurrentControlSet\Services\Spooler'
$depends = @((Get-ItemProperty -Path $key).DependOnService | Where-Object { $_ }) + 'EventLog'
$list = $depends -join '/'
& sc.exe config Spooler depend= $list
if ($LASTEXITCODE -ne 0) { throw "sc.exe config failed with $LASTEXITCODE" }
Restart-Service -Name Spooler -Force
if ((Get-Service -Name Spooler).Status -ne 'Running') { throw 'The spooler did not come back.' }
