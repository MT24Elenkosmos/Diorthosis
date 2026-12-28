# Sets the clock from the internet. Asks before every change.
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param()
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

$found = Get-Finding "$PSScriptRoot\check.ps1"
if ($found.Cause -eq 'ClockWrong' -and $PSCmdlet.ShouldProcess('the clock of this computer', 'Set to internet time')) {
    if ((Get-CimInstance Win32_Service -Filter "Name='W32Time'").StartMode -eq 'Disabled') { Set-Service W32Time -StartupType Automatic }
    Start-Service W32Time
    w32tm /resync /force | Out-Null
    Start-Sleep 5

    # When the time servers do not answer, take the time from the web.
    $found = Get-Finding "$PSScriptRoot\check.ps1"
    if ($found.Cause -eq 'ClockWrong') { Set-Date -Adjust ([timespan]::FromMinutes(-$found.Items[0])) | Out-Null }
}
Get-Finding "$PSScriptRoot\check.ps1"
