# Fault: No website opens because someone typed the DNS server of an old router into the network adapter, and that router is gone.
# Area: internet
# Fixable: yes
# Source: https://www.freecodecamp.org/news/how-to-fix-dns-server-not-responding-error-windows-10/
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$main = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
Set-DnsClientServerAddress -InterfaceIndex $main.InterfaceIndex -ServerAddresses '192.168.0.1'
Clear-DnsClientCache
