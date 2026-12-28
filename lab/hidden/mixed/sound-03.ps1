# Fault: There is no sound because somebody made Windows Audio log on as an ordinary user account whose password has changed since, so it cannot start (error 1069).
# Area: sound
# Fixable: yes
# Source: https://www.dell.com/community/General/quot-Audio-Service-Is-Not-Working-quot-Error-1079/td-p/4565638
# Watch: (Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\Audiosrv).ObjectName -join ' '; (Get-LocalUser).Name -join ' '
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# An ordinary account with today's password, which nobody knows.
$today = ConvertTo-SecureString ('Lab-' + [guid]::NewGuid()) -AsPlainText -Force
New-LocalUser -Name 'Reception' -Password $today -Description 'Front desk' | Out-Null

# The service still holds the password from before the change.
sc.exe config Audiosrv obj= '.\Reception' password= 'FrontDesk-Old-1'
if ($LASTEXITCODE -ne 0) { throw "sc.exe config ended with $LASTEXITCODE." }

Stop-Service -Name Audiosrv -Force
Start-Service -Name Audiosrv -ErrorAction SilentlyContinue
if ((Get-Service -Name Audiosrv).Status -eq 'Running') { throw 'Windows Audio still starts.' }
