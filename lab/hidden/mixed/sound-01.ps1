# Fault: There is no sound and the speaker icon says the audio service is not running, because a tweak turned off Windows Audio Endpoint Builder, which Windows Audio needs.
# Area: sound
# Fixable: yes
# Source: https://www.winhelponline.com/blog/audio-service-not-running-volume-icon/
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

Set-Service -Name AudioEndpointBuilder -StartupType Disabled
# -Force also stops Windows Audio, which depends on it. Its own start type stays Automatic.
Stop-Service -Name AudioEndpointBuilder -Force

if ((Get-Service -Name Audiosrv).Status -ne 'Stopped') { throw 'Windows Audio is still running.' }
