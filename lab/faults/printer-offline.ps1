# Fault: The printer is set to Use Printer Offline.
# Area: printer
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Get-CimInstance Win32_Printer -Filter "Name='LabGood'" | Set-CimInstance -Property @{ WorkOffline = $true }
