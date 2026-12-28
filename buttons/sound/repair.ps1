# Fixes what check.ps1 found. Asks before every change.
#Requires -RunAsAdministrator
param([switch]$Yes)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

$startServices = {
    param($names)
    if (Confirm-Step 'Give the sound services of Windows their normal settings and start them?') { foreach ($name in $names) { Repair-Service $name } }
}
Repair-Computer "$PSScriptRoot\check.ps1" @{
    ServiceStopped      = $startServices
    ServiceDisabled     = $startServices
    ServiceWrongAccount = $startServices
    ServiceMissingPart  = $startServices
}
