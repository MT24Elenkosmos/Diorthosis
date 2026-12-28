# Fault: The network printer is switched off or its cable is out: nothing answers at its address, and every document ends in an error in its queue.
# Area: printer
# Fixable: no
# Source: https://helpdeskgeek.com/fix-printer-offline-windows-10-11/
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

$port = 'IP_192.0.2.44'
Add-PrinterPort -Name $port -PrinterHostAddress '192.0.2.44'
Set-Printer -Name 'LabGood' -PortName $port
# The lab port is taken away so that no other way to the printer is left on this computer.
Remove-PrinterPort -Name 'C:\lab-paper.pdf' -ErrorAction SilentlyContinue

if ((Get-Printer -Name 'LabGood').PortName -ne $port) { throw 'Not in place: the port did not change.' }
if (Test-Page) { throw 'Not in place: a page still comes out.' }
Start-Sleep -Seconds 70   # long enough for Windows to give up on the address and show the error
if (@(Get-PrintJob -PrinterName 'LabGood').Count -lt 1) { throw 'Not in place: no page is waiting.' }
