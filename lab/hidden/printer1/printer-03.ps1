# Fault: One document in the printer's queue was paused by mistake, so it never comes out although the printer itself is ready.
# Area: printer
# Fixable: yes
# Source: https://support.microsoft.com/en-US/Windows/Hardware/Printer/fix-print-job-stuck-in-queue-errors-in-windows
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$printer = Get-CimInstance -ClassName Win32_Printer -Filter "Name='LabGood'"

# Hold the queue for a moment so the document can be caught, pause only that document, then let the queue go.
$answer = Invoke-CimMethod -InputObject $printer -MethodName Pause
if ($answer.ReturnValue -ne 0) { throw "Pause answered $($answer.ReturnValue)" }
'Invoice 2041' | Out-Printer -Name 'LabGood'
$job = $null
for ($i = 0; $i -lt 30 -and -not $job; $i++) {
    Start-Sleep -Seconds 1
    $job = Get-PrintJob -PrinterName 'LabGood' | Select-Object -First 1
}
if (-not $job) { throw 'The document did not reach the queue.' }
Start-Sleep -Seconds 3
Suspend-PrintJob -PrinterName 'LabGood' -ID $job.Id
$answer = Invoke-CimMethod -InputObject $printer -MethodName Resume
if ($answer.ReturnValue -ne 0) { throw "Resume answered $($answer.ReturnValue)" }

Start-Sleep -Seconds 70
if (-not (Get-PrintJob -PrinterName 'LabGood')) { throw 'The paused document left the queue, the fault did not take.' }
