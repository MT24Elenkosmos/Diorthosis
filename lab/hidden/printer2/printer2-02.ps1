# Fault: 'Use Printer Offline' is ticked for the printer, so Windows keeps every document on the computer although the printer itself is fine.
# Area: printer
# Fixable: yes
# Source: https://support.microsoft.com/en-us/help/4496876/windows-10-troubleshooting-offline-printer-problems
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

$printer = Get-WmiObject -Class Win32_Printer -Filter "Name='LabGood'"
$printer.WorkOffline = $true
try { [void]$printer.Put() } catch { Write-Host "WMI refused: $_" }
if (-not (Get-WmiObject -Class Win32_Printer -Filter "Name='LabGood'").WorkOffline) {
    $key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers\LabGood'
    Stop-Service -Name Spooler -Force
    Set-ItemProperty -Path $key -Name Attributes -Value ((Get-ItemProperty -Path $key).Attributes -bor 0x400)
    Start-Service -Name Spooler
    Start-Sleep -Seconds 5
}

if (Test-Page) { throw 'Not in place: a page still comes out.' }
if (-not (Get-WmiObject -Class Win32_Printer -Filter "Name='LabGood'").WorkOffline) { throw 'Not in place: the printer is not marked offline.' }
if (@(Get-PrintJob -PrinterName 'LabGood').Count -lt 1) { throw 'Not in place: no page is waiting.' }
