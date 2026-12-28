# Fault: The office closes the printer for four hours of the day in its Advanced settings; the closed time is ten hours away, and pages come out normally now.
# Area: healthy
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2003/cc779416(v=ws.10)?redirectedfrom=MSDN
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

# Closed from ten to fourteen hours from now, so it is open now even if Windows reads the numbers as local time.
$now = [int][math]::Floor([datetime]::UtcNow.TimeOfDay.TotalMinutes)
$opens = [math]::Max(1, ($now + 840) % 1440)
$closes = [math]::Max(1, ($now + 600) % 1440)
Set-Printer -Name 'LabGood' -StartTime $opens -UntilTime $closes

$printer = Get-Printer -Name 'LabGood'
if ($printer.StartTime -eq $printer.UntilTime) { throw 'Not in place: no hours are set.' }
if (-not (Test-Page)) { throw 'Not healthy: the page did not come out.' }
