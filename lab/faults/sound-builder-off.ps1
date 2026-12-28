# Fault: The service that finds speakers is turned off.
# Area: sound
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Set-Service AudioEndpointBuilder -StartupType Disabled; Stop-Service AudioEndpointBuilder -Force
