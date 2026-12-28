# Fault: Nothing opens and Windows shows no connection, because the network adapter was switched off in Network Connections.
# Area: internet
# Fixable: yes
# Source: https://support.microsoft.com/windows/fix-ethernet-connection-problems-in-windows-2311254e-cab8-42d6-90f3-cb0b9f63645f
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$main = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
Get-NetAdapter -InterfaceIndex $main.InterfaceIndex | Disable-NetAdapter -Confirm:$false
Start-Sleep -Seconds 5
