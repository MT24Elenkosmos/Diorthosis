# Fault: On the printer's Security tab someone ticked Deny for Everyone to keep others off it, so now nobody can print and Windows says access denied.
# Area: printer
# Fixable: yes
# Source: https://h30434.www3.hp.com/t5/Printer-Setup-Software-Drivers/Accidentally-removed-access-to-everyone-on-my-printer-driver/m-p/6569172
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$old = (Get-Printer -Name 'LabGood' -Full).PermissionSDDL
if (-not $old) { throw 'The printer gave no permissions to start from.' }

# SW + RC is what the tick box 'Print' stands for. A deny entry goes first in the list.
$new = $old -replace '(D:[A-Z]*)\(', '$1(D;;SWRC;;;WD)('
if ($new -eq $old) { throw 'The permissions were not in the expected form.' }
Set-Printer -Name 'LabGood' -PermissionSDDL $new
