# Fault: The printer is paused.
# Area: printer
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Get-CimInstance Win32_Printer -Filter "Name='LabGood'" | Invoke-CimMethod -MethodName Pause | Out-Null
