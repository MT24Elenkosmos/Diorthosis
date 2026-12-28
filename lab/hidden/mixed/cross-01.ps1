# Fault: No secure website opens and the browser complains about certificates; the other half of the trouble is the clock, which fell back to 1 January 2021 after the BIOS was reset.
# Area: internet
# Fixable: yes
# Source: https://support.mozilla.org/en-US/kb/troubleshoot-time-errors-secure-websites/revision/255120
# Watch: $p = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters; 'type ' + $p.Type; 'server ' + $p.NtpServer; $c = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Config; 'limits ' + $c.MaxPosPhaseCorrection + ' ' + $c.MaxNegPhaseCorrection
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# With the normal 15 hour limit Windows Time does not repair a gap of years.
$config = 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Config'
Set-ItemProperty -Path $config -Name MaxPosPhaseCorrection -Value 54000 -Type DWord
Set-ItemProperty -Path $config -Name MaxNegPhaseCorrection -Value 54000 -Type DWord
if ((Get-Service -Name W32Time).Status -eq 'Running') {
    Restart-Service -Name W32Time -Force
    Start-Sleep -Seconds 20
}

Set-Date -Date ([datetime]::new(2021, 1, 1, 0, 3, 0)) | Out-Null
Start-Sleep -Seconds 30
if ([datetime]::UtcNow.Year -gt 2021) { throw 'The clock was corrected by itself.' }
