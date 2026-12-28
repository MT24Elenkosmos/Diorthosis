# Fault: An address of another network was typed in by hand.
# Area: internet
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$a = (Get-NetIPConfiguration | Where-Object IPv4DefaultGateway).InterfaceAlias
netsh interface ipv4 set address name="$a" static 192.168.77.10 255.255.255.0 192.168.77.1; Start-Sleep 5
