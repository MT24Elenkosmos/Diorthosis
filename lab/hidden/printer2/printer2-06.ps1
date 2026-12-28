# Fault: The printer entry people use was left on LPT1, a socket this computer does not have, while a second entry (Copy 1) of the same printer stands on the right port; documents never come out.
# Area: printer
# Fixable: yes
# Source: https://www.epson.eu/en_EU/faq/KA-01496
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

$good = Get-Printer -Name 'LabGood'
Add-Printer -Name 'LabGood (Copy 1)' -DriverName $good.DriverName -PortName $good.PortName
if (-not (Get-PrinterPort -Name 'LPT1:' -ErrorAction SilentlyContinue)) { Add-PrinterPort -Name 'LPT1:' }
Set-Printer -Name 'LabGood' -PortName 'LPT1:'

if ((Get-Printer -Name 'LabGood').PortName -ne 'LPT1:') { throw 'Not in place: the port did not change.' }
if ((Get-Printer -Name 'LabGood (Copy 1)').PortName -ne 'C:\lab-paper.pdf') { throw 'Not in place: the copy is not on the right port.' }
if (Test-Page) { throw 'Not in place: a page still comes out.' }
