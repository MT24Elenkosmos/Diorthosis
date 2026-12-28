# Fault: The sound service is stopped.
# Area: sound
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Stop-Service Audiosrv -Force
