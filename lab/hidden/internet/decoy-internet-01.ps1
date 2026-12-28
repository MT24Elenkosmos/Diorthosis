# Fault: The adapter uses public DNS servers typed in by hand instead of the ones the router offers, and every site opens.
# Area: healthy
# Fixable: yes
# Source: https://developers.google.com/speed/public-dns/docs/using
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$main = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
Set-DnsClientServerAddress -InterfaceIndex $main.InterfaceIndex -ServerAddresses '1.1.1.1', '8.8.8.8'
Clear-DnsClientCache
Start-Sleep -Seconds 3
