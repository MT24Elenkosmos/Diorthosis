# Fault: A name server that does not answer was typed in by hand.
# Area: internet
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$a = (Get-NetIPConfiguration | Where-Object IPv4DefaultGateway).InterfaceAlias
Set-DnsClientServerAddress -InterfaceAlias $a -ServerAddresses 192.0.2.53; Clear-DnsClientCache
