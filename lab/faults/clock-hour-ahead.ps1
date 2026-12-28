# Fault: The clock is one hour ahead.
# Area: clock
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Stop-Service W32Time; Set-Date (Get-Date).AddHours(1) | Out-Null
