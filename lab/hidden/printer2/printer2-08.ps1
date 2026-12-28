# Fault: The printer was given fixed working hours in its Advanced settings (one hour, half a day from now), so documents sent at any other time just wait.
# Area: printer
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2003/cc779416(v=ws.10)?redirectedfrom=MSDN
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

# Twelve hours away, so the hour is not now even if Windows reads the numbers as local time.
$now = [int][math]::Floor([datetime]::UtcNow.TimeOfDay.TotalMinutes)
$from = [math]::Max(1, ($now + 720) % 1440)
$until = [math]::Max(1, ($from + 60) % 1440)
Set-Printer -Name 'LabGood' -StartTime $from -UntilTime $until

$printer = Get-Printer -Name 'LabGood'
if ($printer.StartTime -eq $printer.UntilTime) { throw 'Not in place: no hours are set.' }
if (Test-Page) { throw 'Not in place: a page still comes out.' }
if (@(Get-PrintJob -PrinterName 'LabGood').Count -lt 1) { throw 'Not in place: no page is waiting.' }
