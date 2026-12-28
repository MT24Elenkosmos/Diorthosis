# Fault: English Windows with French formats: dates are written day/month/year and numbers with a decimal comma; the clock is right.
# Area: healthy
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/powershell/module/international/set-culture
# Watch: $i = Get-ItemProperty 'HKCU:\Control Panel\International'; $i.LocaleName + ' ' + $i.sShortDate
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# Counts for every program that starts from now on.
Set-Culture -CultureInfo 'fr-FR'
$format = (Get-ItemProperty -Path 'HKCU:\Control Panel\International').sShortDate
if ($format -notlike 'dd/MM/*') { throw "The date format is $format." }
