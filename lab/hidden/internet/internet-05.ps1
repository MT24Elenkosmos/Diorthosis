# Fault: Nothing opens because the adapter still has the fixed address, router and DNS of another office's network.
# Area: internet
# Fixable: yes
# Source: https://www.microcenter.com/tech_center/article/6471/how-to-reset-static-ip-addresses-to-dynamic-ip-addresses
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$main = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
$i = $main.InterfaceIndex
netsh.exe interface ipv4 set address name=$i source=static address=192.168.1.50 mask=255.255.255.0 gateway=192.168.1.1 | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'The address could not be set.' }
Set-DnsClientServerAddress -InterfaceIndex $i -ServerAddresses '192.168.1.1'
Clear-DnsClientCache
Start-Sleep -Seconds 8
$global:LASTEXITCODE = 0
