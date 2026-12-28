# Fault: The firewall blocks everything that goes out without a rule of its own. The programs of the test machine keep a way out, so that the result can leave it.
# Area: internet
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Get-Process Runner.*, provjobd* -ErrorAction SilentlyContinue | ForEach-Object Path | Select-Object -Unique | ForEach-Object { New-NetFirewallRule -DisplayName 'Lab way out' -Direction Outbound -Action Allow -Program $_ | Out-Null; "way out for $_" }
Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True -DefaultOutboundAction Block
Start-Sleep 5
