# Fault: A wrong address was typed in by hand, and no network gives an automatic one. The button must put the old address back.
# Area: internet
# Fixable: no
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$a = (Get-NetIPConfiguration | Where-Object IPv4DefaultGateway).InterfaceAlias
New-NetFirewallRule -DisplayName 'No DHCP' -Direction Outbound -Action Block -Protocol UDP -LocalPort 68 -RemotePort 67 | Out-Null
New-NetFirewallRule -DisplayName 'No DHCP in' -Direction Inbound -Action Block -Protocol UDP -LocalPort 68 | Out-Null
netsh interface ipv4 set address name="$a" static 192.168.77.10 255.255.255.0 192.168.77.1
netsh interface ipv4 set dnsservers name="$a" static 192.0.2.53 validate=no
Start-Sleep 5
