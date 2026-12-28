# Fault: The hour is right but the date is one day ahead, and nothing corrects it, because Windows Time is set to take the time from a company domain and this computer is in no domain.
# Area: clock
# Fixable: yes
# Source: https://learn.microsoft.com/windows-server/networking/windows-time-service/Windows-Time-Service-Tools-and-Settings
# Watch: $p = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters; 'type ' + $p.Type; 'server ' + $p.NtpServer
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

if ((Get-CimInstance -ClassName Win32_ComputerSystem).PartOfDomain) { throw 'This computer is in a domain.' }

# What "w32tm /config /syncfromflags:domhier" writes.
$parameters = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
Set-ItemProperty -Path $parameters -Name Type -Value 'NT5DS' -Type String
if ((Get-Service -Name W32Time).Status -eq 'Running') { Restart-Service -Name W32Time -Force }

$before = [datetime]::UtcNow
Set-Date -Adjust ([timespan]::FromDays(1)) | Out-Null
Start-Sleep -Seconds 30
if ([math]::Abs(([datetime]::UtcNow - $before).TotalMinutes) -lt 3) { throw 'The clock was corrected by itself.' }
