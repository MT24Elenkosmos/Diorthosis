# Fixes what check.ps1 found. Asks before every change.
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param()
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

$found = Get-Finding "$PSScriptRoot\check.ps1"
if (-not $found.Healthy -and $PSCmdlet.ShouldProcess('Windows sound services', 'Turn on and start')) {
    foreach ($name in $found.Items) {
        Set-Service $name -StartupType Automatic
        Start-Service $name
    }
}
Get-Finding "$PSScriptRoot\check.ps1"
