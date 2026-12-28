# Fault: Nothing opens because a removed security program left its own dead DNS server on the adapter and also a firewall rule that blocks all web traffic.
# Area: internet
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/answers/questions/3862952/lost-internet-capabilities-after-uninstalling-nort
# Watch: 'rules ' + @((Get-Item HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules).Property).Count
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$main = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True
New-NetFirewallRule -DisplayName 'Safe Web Shield' -Direction Outbound -Action Block -Protocol TCP -RemotePort 80, 443 | Out-Null
Set-DnsClientServerAddress -InterfaceIndex $main.InterfaceIndex -ServerAddresses '192.168.50.10'
Clear-DnsClientCache
Start-Sleep -Seconds 5
