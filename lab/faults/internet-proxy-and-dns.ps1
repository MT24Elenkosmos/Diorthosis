# Fault: A dead proxy and a dead name server at once.
# Area: internet
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$a = (Get-NetIPConfiguration | Where-Object IPv4DefaultGateway).InterfaceAlias
$k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'; Set-ItemProperty $k ProxyServer '127.0.0.1:9999'; Set-ItemProperty $k ProxyEnable 1
Set-DnsClientServerAddress -InterfaceAlias $a -ServerAddresses 192.0.2.53; Clear-DnsClientCache
