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
            if ($now.Cause -eq 'ClockWrong') {
                $null = Set-Date -Adjust ([timespan]::FromMinutes(-$now.Items[0]))
                $server = (Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters).NtpServer
                if (Confirm-Step "The clock is set, but Windows could not reach its time server ('$server'), so it will drift again. Use time.windows.com from now on?") {
                    w32tm /config "/manualpeerlist:time.windows.com,0x9" /syncfromflags:manual /update | Out-Null
                }
            }
        }
    }
}
