# Compares the clock of the computer with the internet. Looks only, changes nothing.
$ErrorActionPreference = 'Stop'

# Plain http on purpose: secure sites refuse a computer whose clock is wrong.
try {
    $web = [datetimeoffset]::Parse((Invoke-WebRequest 'http://www.msftconnecttest.com/connecttest.txt' -UseBasicParsing -DisableKeepAlive -TimeoutSec 10).Headers.Date, [cultureinfo]::InvariantCulture)
    $minutes = [math]::Round(([datetimeoffset]::Now - $web).TotalMinutes, 1)
    $cause = if ([math]::Abs($minutes) -gt 2) { 'ClockWrong' } else { 'None' }
}
catch { $cause = 'CannotCheck'; $minutes = $null }

$message = @{
    None        = 'The clock is right. If the hour still looks wrong, check the time zone.'
    ClockWrong  = "The clock is wrong by $minutes minutes."
    CannotCheck = 'The clock cannot be checked without internet.'
}[$cause]

$healthy = switch ($cause) { 'None' { $true } 'ClockWrong' { $false } default { $null } }
[pscustomobject]@{ Healthy = $healthy; Cause = $cause; Message = $message; Items = @($minutes) }
