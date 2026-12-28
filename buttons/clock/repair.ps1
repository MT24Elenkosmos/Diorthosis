# Sets the clock from the internet. Asks before every change.
#Requires -RunAsAdministrator
param([switch]$Yes)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

Repair-Computer "$PSScriptRoot\check.ps1" @{
    ClockWrong = {
        if (Confirm-Step 'Set the clock of this computer to internet time?') {
            try { if ((Get-ServiceProblem W32Time) -ne 'None') { Repair-Service W32Time } } catch { Write-Host "The time service does not start: $($_.Exception.Message)" }
            w32tm /resync /force | Out-Null
            Start-Sleep 5

            # When the time service did not help, take the time from the web.
            $now = Get-Finding "$PSScriptRoot\check.ps1"
            if ($now.Cause -eq 'ClockWrong') { $null = Set-Date -Adjust ([timespan]::FromMinutes(-$now.Items[0])) }
        }
    }
}
