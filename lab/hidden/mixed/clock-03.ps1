# Fault: The clock is 11 minutes slow, because the computer asks an old office server for the time and that server was taken away.
# Area: clock
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/troubleshoot/windows-server/identity/error-message-run-w32tm-resync-no-time-data-available
# Watch: $p = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters; 'type ' + $p.Type; 'server ' + $p.NtpServer
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

$parameters = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
Set-ItemProperty -Path $parameters -Name NtpServer -Value '192.0.2.10,0x8' -Type String
Set-ItemProperty -Path $parameters -Name Type -Value 'NTP' -Type String
if ((Get-Service -Name W32Time).Status -eq 'Running') { Restart-Service -Name W32Time -Force }

$before = [datetime]::UtcNow
Set-Date -Adjust ([timespan]::FromMinutes(-11)) | Out-Null
Start-Sleep -Seconds 30
if ([math]::Abs(([datetime]::UtcNow - $before).TotalMinutes) -lt 3) { throw 'The clock was corrected by itself.' }
