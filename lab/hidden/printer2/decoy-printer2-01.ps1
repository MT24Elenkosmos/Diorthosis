# Fault: An old printer that is kept as a spare is paused on purpose and not connected; no document is waiting for it and the printer in use works.
# Area: healthy
# Fixable: yes
# Source: https://learn.microsoft.com/windows/win32/cimwin32prov/win32-printer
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

$name = 'Spare Laser (storage room)'
$port = 'IP_192.0.2.90'
Add-PrinterPort -Name $port -PrinterHostAddress '192.0.2.90'
Add-Printer -Name $name -DriverName (Get-Printer -Name 'LabGood').DriverName -PortName $port -Comment 'Paused on purpose. Not connected.'
$answer = Invoke-CimMethod -InputObject (Get-CimInstance -ClassName Win32_Printer -Filter "Name='$name'") -MethodName Pause
if ($answer.ReturnValue -ne 0) { throw "Pause answered $($answer.ReturnValue)." }

if (@(Get-PrintJob -PrinterName $name).Count -ne 0) { throw 'Not healthy: a page is waiting for the spare printer.' }
if (-not (Test-Page)) { throw 'Not healthy: the page did not come out.' }
