# Fault: The clock is 52 minutes fast and stays so, because the Windows Time service was disabled (error 1058 when Windows tries to synchronise).
# Area: clock
# Fixable: yes
# Source: https://www.thewindowsclub.com/windows-time-service-not-working-synchronization-fails-error
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

Set-Service -Name W32Time -StartupType Disabled
Stop-Service -Name W32Time -Force

$before = [datetime]::UtcNow
Set-Date -Adjust ([timespan]::FromMinutes(52)) | Out-Null
Start-Sleep -Seconds 15
if ([math]::Abs(([datetime]::UtcNow - $before).TotalMinutes) -lt 3) { throw 'The clock was corrected by itself.' }
