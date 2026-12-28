# Fault: The printer was moved to the wrong port (LPT1, where nothing is connected) while its real port is still in the list, so documents stay in the queue.
# Area: printer
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/answers/a/5209720
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
if (-not (Get-PrinterPort | Where-Object { $_.Name -eq 'LPT1:' })) { Add-PrinterPort -Name 'LPT1:' }
Set-Printer -Name 'LabGood' -PortName 'LPT1:'

if ((Get-Printer -Name 'LabGood').PortName -ne 'LPT1:') { throw 'The port did not change, the fault did not take.' }
if (-not (Get-PrinterPort | Where-Object { $_.Name -eq 'C:\lab-paper.pdf' })) { throw 'The real port is gone, the case would not be fair.' }
