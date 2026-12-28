# Fault: The hosts file has a harmless line for a home server.
# Area: healthy
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Add-Content "$env:SystemRoot\System32\drivers\etc\hosts" "`r`n192.168.1.20 myserver"
