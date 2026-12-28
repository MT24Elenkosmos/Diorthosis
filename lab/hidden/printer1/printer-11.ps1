# Fault: The office network printer is switched off or its cable is out, so it does not answer at its address and pages wait in the queue.
# Area: printer
# Fixable: no
# Source: https://support.microsoft.com/en-us/windows/fix-printer-connection-and-printing-problems-in-windows-fb830bff-7702-6349-33cd-9443fe987f73
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
# From here on LabGood is a network printer, and its only connection is an address where nothing answers.
Add-PrinterPort -Name 'IP_192.0.2.50' -PrinterHostAddress '192.0.2.50'
Set-Printer -Name 'LabGood' -PortName 'IP_192.0.2.50'
Restart-Service -Name Spooler -Force
Start-Sleep -Seconds 3

# The old file port goes away, so no setting on this computer can bring the page out.
for ($i = 0; $i -lt 6; $i++) {
    try { Remove-PrinterPort -Name 'C:\lab-paper.pdf'; break } catch { Start-Sleep -Seconds 5 }
}
if (Get-PrinterPort | Where-Object { $_.Name -eq 'C:\lab-paper.pdf' }) { throw 'The old port is still there, the case would not be fair.' }
if ((Get-Printer -Name 'LabGood').PortName -ne 'IP_192.0.2.50') { throw 'The port did not change, the fault did not take.' }

'Monthly report' | Out-Printer -Name 'LabGood'
Start-Sleep -Seconds 90
