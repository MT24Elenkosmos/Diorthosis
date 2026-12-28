# Fault: Windows Audio Endpoint Builder starts by hand instead of automatically and the sound scheme is 'No Sounds'; sound works, because Windows Audio starts the builder itself, and the owner wants no beeps.
# Area: healthy
# Fixable: yes
# Source: https://www.winhelponline.com/blog/audio-service-not-running-volume-icon/
# Watch: 'scheme ' + (Get-ItemProperty HKCU:\AppEvents\Schemes).'(default)'
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# Windows Audio stays Automatic and depends on this service, so it is started at every start of Windows.
Set-Service -Name AudioEndpointBuilder -StartupType Manual

# The choice "No Sounds" in the sound settings.
if (-not (Test-Path -Path 'HKCU:\AppEvents\Schemes')) { New-Item -Path 'HKCU:\AppEvents\Schemes' -Force | Out-Null }
Set-ItemProperty -Path 'HKCU:\AppEvents\Schemes' -Name '(Default)' -Value '.None'
Get-ChildItem -Path 'HKCU:\AppEvents\Schemes\Apps' -Recurse -ErrorAction SilentlyContinue |
    Where-Object PSChildName -eq '.Current' |
    Set-ItemProperty -Name '(Default)' -Value ''

foreach ($name in 'AudioEndpointBuilder', 'Audiosrv') {
    if ((Get-Service -Name $name).Status -ne 'Running') { throw "$name does not run." }
}
