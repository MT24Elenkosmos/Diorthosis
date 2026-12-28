# Fault: The clock is a day behind, on a Windows with the Arabic formats of Saudi Arabia (another calendar).
# Area: clock
# Fixable: yes
# Watch: (Get-Culture).Name
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Set-Culture ar-SA; Stop-Service W32Time; Set-Date (Get-Date).AddDays(-1) | Out-Null
