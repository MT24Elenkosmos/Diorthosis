# Fault: The printer is set to be available only during one hour of the day, so anything sent at another time just waits in the queue.
# Area: printer
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/dotnet/api/system.printing.printqueue.starttimeofday
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
# Minutes after midnight UTC. The hour starts between two and three hours from now and never crosses midnight.
$hour = ([DateTime]::UtcNow.Hour + 3) % 24
$start = $hour * 60
$until = $start + 59
Set-Printer -Name 'LabGood' -StartTime $start -UntilTime $until

$printer = Get-Printer -Name 'LabGood' -Full
if ($printer.StartTime -ne $start -or $printer.UntilTime -ne $until) { throw 'The hours were not saved, the fault did not take.' }
