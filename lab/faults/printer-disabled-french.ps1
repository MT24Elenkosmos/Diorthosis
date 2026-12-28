# Fault: The print service is turned off, on a Windows with French formats.
# Area: printer
# Fixable: yes
# Watch: (Get-Culture).Name
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Set-Culture fr-FR; Set-Service Spooler -StartupType Disabled; Stop-Service Spooler -Force
