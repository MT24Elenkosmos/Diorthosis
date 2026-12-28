# Finds out whether Windows itself stops the sound. Looks only, changes nothing.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

# The second service needs the first one.
$down  = @('AudioEndpointBuilder', 'Audiosrv' | Where-Object { (Get-ServiceProblem $_) -ne 'None' })
$cause = if ($down) { "Service$(Get-ServiceProblem $down[0])" } else { 'None' }

$message = @{
    None                = 'The sound services of Windows run. If there is still no sound, check the volume, the mute button and the chosen speaker.'
    ServiceStopped      = 'A sound service of Windows is stopped.'
    ServiceDisabled     = 'A sound service of Windows is turned off.'
    ServiceWrongAccount = 'A sound service of Windows cannot start, because it is set to use a wrong account.'
    ServiceMissingPart  = 'A sound service of Windows cannot start, because it waits for a program that is no longer there.'
}[$cause]

[pscustomobject]@{ Healthy = $cause -eq 'None'; Cause = $cause; Message = $message; Items = $down }
