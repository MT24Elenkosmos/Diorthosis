# Fault: The printer has opening hours set on its Advanced tab, but they cover the whole day (00:00 to 23:59 UTC), so it prints at any time.
# Area: healthy
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/dotnet/api/system.printing.printqueue.starttimeofday
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
# Minutes after midnight UTC.
Set-Printer -Name 'LabGood' -StartTime 0 -UntilTime 1439
if ((Get-Printer -Name 'LabGood' -Full).UntilTime -ne 1439) { throw 'The hours were not saved.' }
