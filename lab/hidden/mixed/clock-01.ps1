# Fault: After a long weekend switched off with a weak battery on the main board the clock is more than three days behind, and Windows Time refuses to correct a gap of more than 15 hours.
# Area: clock
# Fixable: yes
# Source: https://www.dell.com/support/kbdoc/en-in/000226718/windows-server-clock-will-not-synchronize-due-to-large-time-difference?lang=en
# Watch: $p = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters; 'type ' + $p.Type; 'server ' + $p.NtpServer; $c = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Config; 'limits ' + $c.MaxPosPhaseCorrection + ' ' + $c.MaxNegPhaseCorrection
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# 54000 seconds (15 hours) is the normal limit of a computer without a domain. Written out so that both systems have it.
$config = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Config'
Set-ItemProperty -Path $config -Name MaxPosPhaseCorrection -Value 54000 -Type DWord
Set-ItemProperty -Path $config -Name MaxNegPhaseCorrection -Value 54000 -Type DWord
if ((Get-Service -Name W32Time).Status -eq 'Running') {
    Restart-Service -Name W32Time -Force
    Start-Sleep -Seconds 20
}

$before = [datetime]::UtcNow
Set-Date -Adjust ([timespan]::FromHours(-79)) | Out-Null
Start-Sleep -Seconds 30
if ([math]::Abs(([datetime]::UtcNow - $before).TotalMinutes) -lt 3) { throw 'The clock was corrected by itself.' }
