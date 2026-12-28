# Fault: Two causes: a leftover copy of the printer with a dead address became the default and a page is stuck in it, and the user stopped the Print Spooler to clear it and never started it again.
# Area: printer
# Fixable: yes
# Source: https://support.microsoft.com/en-us/windows/fix-printer-connection-and-printing-problems-in-windows-fb830bff-7702-6349-33cd-9443fe987f73
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$driver = (Get-Printer -Name 'LabGood').DriverName
$copy = 'LabGood (Copy 1)'
Add-PrinterPort -Name 'IP_192.0.2.77' -PrinterHostAddress '192.0.2.77'
Add-Printer -Name $copy -DriverName $driver -PortName 'IP_192.0.2.77'

$null = Get-CimInstance -ClassName Win32_Printer -Filter "Name='$copy'" | Invoke-CimMethod -MethodName SetDefaultPrinter
'Order 118' | Out-Printer -Name $copy
Start-Sleep -Seconds 85
if (-not (Get-PrintJob -PrinterName $copy)) { throw 'The page is not stuck, the first cause did not take.' }

# First half of the well-known recipe 'stop the spooler, empty the folder, start it again'.
Stop-Service -Name Spooler -Force
if ((Get-Service -Name Spooler).Status -ne 'Stopped') { throw 'The spooler still runs, the second cause did not take.' }
