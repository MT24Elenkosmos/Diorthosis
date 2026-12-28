# Fault: Documents went to the old printer that was replaced; nothing answers at its address any more and they sit in its queue for ever.
# Area: printer
# Fixable: yes
# Source: https://support.microsoft.com/en-us/windows/fix-print-job-stuck-in-queue-errors-in-windows-9ee21bad-4488-45b5-b497-2d8299bd74aa
# Watch: Get-Printer | ForEach-Object { $_.Name + ': ' + $_.PrinterStatus + ', port ' + $_.PortName + ', pages ' + $_.JobCount }
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

$name = 'Office Laser old'
$port = 'IP_192.0.2.61'
Add-PrinterPort -Name $port -PrinterHostAddress '192.0.2.61'
Add-Printer -Name $name -DriverName (Get-Printer -Name 'LabGood').DriverName -PortName $port
$old = Get-CimInstance -ClassName Win32_Printer -Filter "Name='$name'"
try { [void](Invoke-CimMethod -InputObject $old -MethodName SetDefaultPrinter) } catch { Write-Host "Default not set: $_" }
'Invoice 1', 'Invoice 2' | ForEach-Object { $_ | Out-Printer -Name $name }

Start-Sleep -Seconds 95   # long enough for Windows to give up on the address and show the error
$waiting = @(Get-PrintJob -PrinterName $name)
if ($waiting.Count -lt 2) { throw "Not in place: only $($waiting.Count) of 2 pages are waiting." }
