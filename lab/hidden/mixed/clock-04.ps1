# Fault: The clock on the screen looks right, but the time zone is wrong and the owner moved the hands by hand with 'Set time automatically' off, so the real (UTC) time is hours behind and sign-in codes and message times are wrong.
# Area: clock
# Fixable: yes
# Source: https://helpdeskgeek.com/windows-11-time-zone-wrong-set-manually-auto-sync-fails/
# Watch: $p = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters; 'type ' + $p.Type; 'server ' + $p.NtpServer
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# The switch "Set time automatically" in Settings writes this value when it is off.
$parameters = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters'
Set-ItemProperty -Path $parameters -Name Type -Value 'NoSync' -Type String
if ((Get-Service -Name W32Time).Status -eq 'Running') { Restart-Service -Name W32Time -Force }

$before = [datetime]::UtcNow
$handsOnTheWall = Get-Date
Set-TimeZone -Id 'Arab Standard Time'
[System.TimeZoneInfo]::ClearCachedData()
# Same hour on the screen as before, now in the wrong zone: UTC is 3 hours behind (11 from a Pacific start).
Set-Date -Date $handsOnTheWall | Out-Null

Start-Sleep -Seconds 30
if ([math]::Abs(([datetime]::UtcNow - $before).TotalMinutes) -lt 3) { throw 'The clock was corrected by itself.' }
