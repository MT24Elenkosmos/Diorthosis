# Fault: A firewall rule blocks all web pages.
# Area: internet
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
New-NetFirewallRule -DisplayName 'Block web' -Direction Outbound -Action Block -Protocol TCP -RemotePort 80,443 | Out-Null; Start-Sleep 3
