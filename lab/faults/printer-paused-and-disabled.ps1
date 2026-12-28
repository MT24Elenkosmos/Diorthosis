# Fault: The printer is paused and the print service is turned off.
# Area: printer
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Get-CimInstance Win32_Printer -Filter "Name='LabGood'" | Invoke-CimMethod -MethodName Pause | Out-Null; 'page' | Out-Printer LabGood; Set-Service Spooler -StartupType Disabled; Stop-Service Spooler -Force
