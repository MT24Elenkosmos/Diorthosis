# Fault: A firewall rule blocks one old program.
# Area: healthy
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
New-NetFirewallRule -DisplayName 'Block old program' -Direction Outbound -Action Block -Program 'C:\old\old.exe' | Out-Null
