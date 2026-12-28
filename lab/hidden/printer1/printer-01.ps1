# Fault: A removed printer program left its own service behind in the Print Spooler's dependency list, so the spooler cannot start and nothing prints.
# Area: printer
# Fixable: yes
# Source: https://www.winhelponline.com/blog/fix-spooler-service-error-1068-dependency-failed/
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$key = 'HKLM:\SYSTEM\CurrentControlSet\Services\Spooler'
$depends = @((Get-ItemProperty -Path $key).DependOnService | Where-Object { $_ }) + 'RProcessWatcher'
$list = $depends -join '/'
& sc.exe config Spooler depend= $list
if ($LASTEXITCODE -ne 0) { throw "sc.exe config failed with $LASTEXITCODE" }

# The user restarts the computer or the service: it does not come back.
Stop-Service -Name Spooler -Force
try { Start-Service -Name Spooler } catch { Write-Output "As expected: $($_.Exception.Message)" }
if ((Get-Service -Name Spooler).Status -eq 'Running') { throw 'The spooler still starts, the fault did not take.' }
