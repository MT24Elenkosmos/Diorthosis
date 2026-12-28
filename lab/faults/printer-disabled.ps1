# Fault: The print service is turned off.
# Area: printer
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Set-Service Spooler -StartupType Disabled; Stop-Service Spooler -Force
