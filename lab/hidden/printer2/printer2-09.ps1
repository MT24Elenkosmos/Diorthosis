# Fault: Two causes at once: documents are stuck in the queue of an old printer that no longer answers, and somebody who tried to stop them disabled the Print Spooler, so now nothing prints at all.
# Area: printer
# Fixable: yes
# Source: https://support.microsoft.com/en-US/Windows/Hardware/Printer/fix-print-spooler-service-not-running-errors-in-windows
# Watch: Get-Printer | ForEach-Object { $_.Name + ': ' + $_.PrinterStatus + ', port ' + $_.PortName + ', pages ' + $_.JobCount }
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

function Test-Page([string]$Name = 'LabGood') {  # a real page: does it reach the paper?
    $start = Get-Date
    try { 'Test page' | Out-Printer -Name $Name } catch { return $false }
    foreach ($second in 1..25) {
        Start-Sleep -Seconds 1
        $paper = Get-Item -Path 'C:\lab-paper.pdf' -ErrorAction SilentlyContinue
        if ($paper -and $paper.Length -gt 0 -and $paper.LastWriteTime -ge $start) { return $true }
    }
    return $false
}

$name = 'Office Laser old'
$port = 'IP_192.0.2.61'
Add-PrinterPort -Name $port -PrinterHostAddress '192.0.2.61'
Add-Printer -Name $name -DriverName (Get-Printer -Name 'LabGood').DriverName -PortName $port
$old = Get-CimInstance -ClassName Win32_Printer -Filter "Name='$name'"
try { [void](Invoke-CimMethod -InputObject $old -MethodName SetDefaultPrinter) } catch { Write-Host "Default not set: $_" }
'Invoice 1', 'Invoice 2' | ForEach-Object { $_ | Out-Printer -Name $name }

Start-Sleep -Seconds 15
if (@(Get-PrintJob -PrinterName $name).Count -lt 2) { throw 'Not in place: the pages are not in the old queue.' }

Set-Service -Name Spooler -StartupType Disabled
try { Stop-Service -Name Spooler -Force } catch { Stop-Process -Name spoolsv -Force }
Start-Sleep -Seconds 65   # Windows 11 can bring a stopped spooler back; a disabled one must stay down

$service = Get-Service -Name Spooler
if ($service.Status -ne 'Stopped' -or $service.StartType -ne 'Disabled') { throw "Not in place: $($service.Status), $($service.StartType)." }
$kept = @(Get-ChildItem -Path "$env:SystemRoot\System32\spool\PRINTERS" -Filter '*.SHD' -Force)
if ($kept.Count -lt 2) { throw "Not in place: only $($kept.Count) of 2 stuck pages are kept on disk." }
if (Test-Page) { throw 'Not in place: a page still comes out.' }
