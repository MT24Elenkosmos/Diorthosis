# Fault: A name server that works was typed in by hand.
# Area: healthy
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$a = (Get-NetIPConfiguration | Where-Object IPv4DefaultGateway).InterfaceAlias
Set-DnsClientServerAddress -InterfaceAlias $a -ServerAddresses 1.1.1.1; Clear-DnsClientCache
