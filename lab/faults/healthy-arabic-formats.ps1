# Fault: Windows with the Arabic formats of Morocco.
# Area: healthy
# Fixable: yes
# Watch: (Get-Culture).Name
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Set-Culture ar-MA
