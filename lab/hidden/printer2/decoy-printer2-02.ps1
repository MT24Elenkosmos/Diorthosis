# Fault: One printer is installed twice on the same port, once for normal pages and once for drafts; both entries print.
# Area: healthy
# Fixable: yes
# Source: https://www.howtogeek.com/362957/how-to-install-the-same-printer-twice-with-different-settings-on-windows/
# Watch: Get-Printer | ForEach-Object { $_.Name + ': ' + $_.PrinterStatus + ', port ' + $_.PortName + ', pages ' + $_.JobCount }
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

function Test-Page([string]$Name = 'LabGood') {  # a real page: does it reach the paper?
    $start = Get-Date
    try { 'Test page' | Out-Printer -Name $Name } catch { return $false }
    foreach ($second in 1..40) {
        Start-Sleep -Seconds 1
        $paper = Get-Item -Path 'C:\lab-paper.pdf' -ErrorAction SilentlyContinue
        if ($paper -and $paper.Length -gt 0 -and $paper.LastWriteTime -ge $start) { return $true }
    }
    return $false
}

$good = Get-Printer -Name 'LabGood'
Add-Printer -Name 'LabGood (Copy 1)' -DriverName $good.DriverName -PortName $good.PortName -Comment 'Same printer, second entry for drafts.'

if ((Get-Printer -Name 'LabGood (Copy 1)').PortName -ne $good.PortName) { throw 'Not in place: the second entry is on another port.' }
if (-not (Test-Page 'LabGood (Copy 1)')) { throw 'Not healthy: the second entry does not print.' }
Start-Sleep -Seconds 3
if (-not (Test-Page 'LabGood')) { throw 'Not healthy: the first entry does not print.' }
