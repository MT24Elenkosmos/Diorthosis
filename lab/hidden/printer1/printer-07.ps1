# Fault: The Windows folder that holds documents on their way to the printer lost its write permission, so every print fails with 'access denied'.
# Area: printer
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/troubleshoot/windows-server/printing/print-fails-on-printer-server-promoted-to-dc
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$folder = Join-Path $env:SystemRoot 'System32\spool\PRINTERS'
Stop-Service -Name Spooler -Force
# Spooler's own scratch files (FP*.SPL and the like) would otherwise be used again.
Get-ChildItem -Path $folder -File -Force | Remove-Item -Force

# Full control minus 'Create files' and 'Create folders' for SYSTEM and Administrators, read only for Users.
$sddl = 'D:P(A;OICI;0x1f01f9;;;SY)(A;OICI;0x1f01f9;;;BA)(A;OICI;0x1200a9;;;BU)'
$acl = New-Object System.Security.AccessControl.DirectorySecurity
$acl.SetSecurityDescriptorSddlForm($sddl, [System.Security.AccessControl.AccessControlSections]::Access)
[System.IO.Directory]::SetAccessControl($folder, $acl)

$probe = Join-Path $folder 'probe.tmp'
try { [System.IO.File]::WriteAllText($probe, 'x') } catch { Write-Output 'As expected: the folder cannot be written.' }
if (Test-Path -Path $probe) { Remove-Item -Path $probe -Force; throw 'The folder is still writable, the fault did not take.' }
Start-Service -Name Spooler
