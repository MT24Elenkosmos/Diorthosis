# Fault: Nothing was changed.
# Area: healthy
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
# nothing
