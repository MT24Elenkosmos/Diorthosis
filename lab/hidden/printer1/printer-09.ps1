# Fault: Two causes: the Print Spooler was switched off for good as a security measure, and the printer itself had been paused before that with a document waiting.
# Area: printer
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/print-spooler-service-not-running
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$printer = Get-CimInstance -ClassName Win32_Printer -Filter "Name='LabGood'"
$answer = Invoke-CimMethod -InputObject $printer -MethodName Pause
if ($answer.ReturnValue -ne 0) { throw "Pause answered $($answer.ReturnValue)" }
'Delivery note 77' | Out-Printer -Name 'LabGood'
Start-Sleep -Seconds 65

# The pause must outlive a restart of the service, or the second cause would vanish by itself.
Restart-Service -Name Spooler -Force
Start-Sleep -Seconds 15
if (-not (Get-PrintJob -PrinterName 'LabGood')) { throw 'The pause did not last, the second cause did not take.' }

Stop-Service -Name Spooler -Force
Set-Service -Name Spooler -StartupType Disabled
if ((Get-Service -Name Spooler).Status -ne 'Stopped') { throw 'The spooler still runs, the first cause did not take.' }
