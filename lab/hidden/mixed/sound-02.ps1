# Fault: There is no sound because Windows Audio waits for a helper service of an audio program that was uninstalled, so it cannot start (error 1075).
# Area: sound
# Fixable: yes
# Source: https://h30434.www3.hp.com/t5/Unanswered-Topics-Notebook/Windows-Audio-not-working-Error-1075/td-p/6209337
# Watch: (Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\Audiosrv).DependOnService -join ' '
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# The audio program had added its helper to the list. The uninstaller removed the helper, not the entry.
sc.exe config Audiosrv depend= 'AudioEndpointBuilder/RpcSs/AudioBoosterService'
if ($LASTEXITCODE -ne 0) { throw "sc.exe config ended with $LASTEXITCODE." }

Stop-Service -Name Audiosrv -Force
Start-Service -Name Audiosrv -ErrorAction SilentlyContinue
if ((Get-Service -Name Audiosrv).Status -eq 'Running') { throw 'Windows Audio still starts.' }
