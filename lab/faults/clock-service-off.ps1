# Fault: The clock is a day behind and the time service is turned off.
# Area: clock
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Set-Service W32Time -StartupType Disabled; Stop-Service W32Time; Set-Date (Get-Date).AddDays(-1) | Out-Null
