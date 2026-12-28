# Fault: The clock is three years behind.
# Area: clock
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Stop-Service W32Time; Set-Date (Get-Date).AddYears(-3) | Out-Null
