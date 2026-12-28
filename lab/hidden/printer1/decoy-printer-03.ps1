# Fault: A spare printer that is put away is kept in the list, paused on purpose and with nothing waiting, while the printer in use works.
# Area: healthy
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/pause-method-in-class-win32-printer
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$name = 'Upstairs printer (spare)'
$driver = (Get-Printer -Name 'LabGood').DriverName
Add-PrinterPort -Name 'IP_192.0.2.90' -PrinterHostAddress '192.0.2.90'
Add-Printer -Name $name -DriverName $driver -PortName 'IP_192.0.2.90' -Comment 'In the cupboard, paused until we need it again'
$spare = Get-CimInstance -ClassName Win32_Printer -Filter "Name='$name'"
$answer = Invoke-CimMethod -InputObject $spare -MethodName Pause
if ($answer.ReturnValue -ne 0) { throw "Pause answered $($answer.ReturnValue)" }
