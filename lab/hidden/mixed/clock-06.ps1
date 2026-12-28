# Fault: The clock is four minutes fast, so sign-in codes from the phone are refused; a policy left over from a former employer still forces a time server that no longer exists.
# Area: clock
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/answers/questions/982205/dc-ntp-server-is-using-local-cmos-clock-only
# Watch: $p = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters; 'type ' + $p.Type; 'server ' + $p.NtpServer; $q = Get-ItemProperty HKLM:\SOFTWARE\Policies\Microsoft\W32Time\Parameters; 'policy ' + $q.Type + ' ' + $q.NtpServer
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# What the policy "Configure Windows NTP Client" writes. It wins over the computer's own settings.
$policy = 'HKLM:\SOFTWARE\Policies\Microsoft\W32Time'
New-Item -Path "$policy\Parameters" -Force | Out-Null
New-Item -Path "$policy\TimeProviders\NtpClient" -Force | Out-Null
Set-ItemProperty -Path "$policy\Parameters" -Name NtpServer -Value 'dc01.oldcompany.invalid,0x9' -Type String
Set-ItemProperty -Path "$policy\Parameters" -Name Type -Value 'NTP' -Type String
$client = @{
    Enabled = 1; CrossSiteSyncFlags = 2; ResolvePeerBackoffMinutes = 15
    ResolvePeerBackoffMaxTimes = 7; SpecialPollInterval = 1024; EventLogFlags = 0
}
foreach ($name in $client.Keys) {
    Set-ItemProperty -Path "$policy\TimeProviders\NtpClient" -Name $name -Value $client[$name] -Type DWord
}
if ((Get-Service -Name W32Time).Status -eq 'Running') { Restart-Service -Name W32Time -Force }

$before = [datetime]::UtcNow
Set-Date -Adjust ([timespan]::FromMinutes(4)) | Out-Null
Start-Sleep -Seconds 30
if ([math]::Abs(([datetime]::UtcNow - $before).TotalMinutes) -lt 3) { throw 'The clock was corrected by itself.' }
