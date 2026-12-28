# Finds out whether Windows itself stops the sound. Looks only, changes nothing.
$ErrorActionPreference = 'Stop'

# The second service needs the first one.
$services = 'AudioEndpointBuilder', 'Audiosrv' | ForEach-Object { Get-CimInstance Win32_Service -Filter "Name='$_'" }
$down     = @($services | Where-Object State -NE 'Running')

$cause = if (-not $down) { 'None' } elseif ($down.StartMode -contains 'Disabled') { 'ServiceDisabled' } else { 'ServiceStopped' }

$message = @{
    None            = 'The sound services of Windows run. If there is still no sound, check the volume, the mute button and the chosen speaker.'
    ServiceStopped  = 'A sound service of Windows is stopped.'
    ServiceDisabled = 'A sound service of Windows is turned off.'
}[$cause]

[pscustomobject]@{ Healthy = $cause -eq 'None'; Cause = $cause; Message = $message; Items = @($down.Name) }
