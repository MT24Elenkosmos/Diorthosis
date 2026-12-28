# Fault: The computer takes the time from Cloudflare and pool.ntp.org instead of time.windows.com; both work and the clock is right.
# Area: healthy
# Fixable: yes
# Source: https://learn.microsoft.com/windows-server/networking/windows-time-service/Windows-Time-Service-Tools-and-Settings
# Watch: $p = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters; 'type ' + $p.Type; 'server ' + $p.NtpServer
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# Only a working setup is a fair decoy: ask the server first.
$answer = w32tm.exe /stripchart /computer:time.cloudflare.com /samples:3 /dataonly | Out-String
if ($answer -notmatch '[+-]\d+\.\d+s') { throw "The time server did not answer: $answer" }

$parameters = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
Set-ItemProperty -Path $parameters -Name NtpServer -Value 'time.cloudflare.com,0x8 pool.ntp.org,0x8' -Type String
Set-ItemProperty -Path $parameters -Name Type -Value 'NTP' -Type String
if ((Get-Service -Name W32Time).Status -eq 'Running') { Restart-Service -Name W32Time -Force }
