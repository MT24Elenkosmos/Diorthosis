# Fault: The printer is ticked as 'Use Printer Offline', so documents pile up in the queue and never print.
# Area: printer
# Fixable: yes
# Source: https://support.microsoft.com/en-us/help/4496876/windows-10-troubleshooting-offline-printer-problems
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$offline = 0x400   # PRINTER_ATTRIBUTE_WORK_OFFLINE
function Get-LabGood { Get-CimInstance -ClassName Win32_Printer -Filter "Name='LabGood'" }

try { Get-LabGood | Set-CimInstance -Property @{ WorkOffline = $true } }
catch { Write-Output "WMI refused: $($_.Exception.Message)" }

if (-not ((Get-LabGood).Attributes -band $offline)) {
    # Same tick, written where the spooler keeps it.
    $key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers\LabGood'
    Stop-Service -Name Spooler -Force
    $now = (Get-ItemProperty -Path $key).Attributes
    Set-ItemProperty -Path $key -Name Attributes -Value ($now -bor $offline) -Type DWord
    Start-Service -Name Spooler
    Start-Sleep -Seconds 5
}
if (-not ((Get-LabGood).Attributes -band $offline)) { throw 'The printer is not offline, the fault did not take.' }

'Letter to the school' | Out-Printer -Name 'LabGood'
Start-Sleep -Seconds 70
