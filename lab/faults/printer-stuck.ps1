# Fault: A page for a printer that is off waits in the queue.
# Area: printer
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
'page' | Out-Printer LabDead; Start-Sleep 110
