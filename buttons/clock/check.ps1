# Compares the clock of the computer with the internet. Looks only, changes nothing.
$ErrorActionPreference = 'Stop'

$minutes = $null
try {
    # Plain http on purpose: secure sites refuse a computer whose clock is wrong.
    $page = Invoke-WebRequest 'http://www.msftconnecttest.com/connecttest.txt' -UseBasicParsing -DisableKeepAlive -TimeoutSec 10
    # The login page of a hotel or cafe answers in the name of every site, with its own clock.
    if ($page.Content -ne 'Microsoft Connect Test') { throw 'Another page answered.' }
    $web = [datetimeoffset]::Parse($page.Headers.Date, [cultureinfo]::InvariantCulture)
    $minutes = [math]::Round(([datetimeoffset]::Now - $web).TotalMinutes, 1)
    $cause = if ([math]::Abs($minutes) -le 2) { 'None' } elseif ((Get-CimInstance Win32_ComputerSystem).PartOfDomain) { 'ClockWrongInOffice' } else { 'ClockWrong' }
}
catch { $cause = 'CannotCheck' }

$message = @{
    None               = 'The clock is right. If the hour still looks wrong, check the time zone.'
    ClockWrong         = "The clock is wrong by $minutes minutes."
    ClockWrongInOffice = "The clock is wrong by $minutes minutes. This computer takes its time from the office network, so tell the person who runs that network."
    CannotCheck        = 'The clock cannot be checked without internet.'
}[$cause]

$healthy = if ($cause -ne 'CannotCheck') { $cause -eq 'None' }
[pscustomobject]@{ Healthy = $healthy; Cause = $cause; Message = $message; Items = @($minutes) }
