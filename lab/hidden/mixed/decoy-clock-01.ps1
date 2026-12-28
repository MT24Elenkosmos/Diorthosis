# Fault: The owner works for an office in Sydney and keeps the computer on Sydney time on purpose, so the screen often shows tomorrow's date; the time itself is right.
# Area: healthy
# Fixable: yes
# Source: https://www.atera.com/blog/how-to-change-the-time-zone-in-windows/
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

Set-TimeZone -Id 'AUS Eastern Standard Time'
if ((Get-TimeZone).Id -ne 'AUS Eastern Standard Time') { throw 'The time zone did not change.' }
