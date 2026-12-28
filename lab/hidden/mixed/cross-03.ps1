# Fault: Nothing prints any more, and the sound is gone too, because a guide for a faster computer had the owner disable the Print Spooler and Windows Audio.
# Area: printer
# Fixable: yes
# Source: https://www.elevenforum.com/t/services-to-disable-in-windows-11.3055/post-61434
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

foreach ($name in 'Spooler', 'Audiosrv') {
    Set-Service -Name $name -StartupType Disabled
    Stop-Service -Name $name -Force
    if ((Get-Service -Name $name).Status -ne 'Stopped') { throw "$name is still running." }
}
