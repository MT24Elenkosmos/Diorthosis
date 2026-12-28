# Fault: The print service is stopped.
# Area: printer
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Stop-Service Spooler -Force
1..6 | ForEach-Object { Start-Sleep 5; "$((Get-Service Spooler).Status)" }   # does Windows start it again by itself?
