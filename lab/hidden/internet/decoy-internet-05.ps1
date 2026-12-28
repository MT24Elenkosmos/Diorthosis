# Fault: A second network adapter that nobody uses is switched off on purpose, and the computer is online through the first one.
# Area: healthy
# Fixable: yes
# Source: https://www.thewindowsclub.com/wifi-working-but-ethernet-not-working-in-windows
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$main = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
$spare = Get-NetAdapter -Physical | Where-Object { $_.ifIndex -ne $main.InterfaceIndex -and $_.Status -ne 'Disabled' } | Select-Object -First 1
if (-not $spare) { throw 'No second adapter on this machine, so there is nothing to switch off.' }
$spare | Disable-NetAdapter -Confirm:$false
Start-Sleep -Seconds 10
$online = $false
foreach ($try in 1..6) {
    try { Invoke-WebRequest -Uri 'https://www.microsoft.com' -UseBasicParsing -TimeoutSec 15 | Out-Null; $online = $true; break }
    catch { Start-Sleep -Seconds 3 }
}
if (-not $online) { Enable-NetAdapter -Name $spare.Name -Confirm:$false; Start-Sleep -Seconds 15; throw 'Not in place: the computer needs this adapter, so it is on again.' }
