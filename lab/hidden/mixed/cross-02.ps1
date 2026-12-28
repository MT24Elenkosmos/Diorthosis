# Fault: The clock is 35 minutes slow and does not synchronise; the internet is down as well, because a DNS server that no longer exists was typed in by hand, so no name is found, not even that of the time server.
# Area: clock
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2008-r2-and-2008/ee410934(v=ws.10)
# Watch: $p = Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters; 'type ' + $p.Type; 'server ' + $p.NtpServer
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

$net = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
Set-DnsClientServerAddress -InterfaceIndex $net.InterfaceIndex -ServerAddresses '192.0.2.53'
Clear-DnsClientCache
# After a restart Windows Time has to look up its server again and cannot.
if ((Get-Service -Name W32Time).Status -eq 'Running') { Restart-Service -Name W32Time -Force }

$before = [datetime]::UtcNow
Set-Date -Adjust ([timespan]::FromMinutes(-35)) | Out-Null
Start-Sleep -Seconds 30
if ([math]::Abs(([datetime]::UtcNow - $before).TotalMinutes) -lt 3) { throw 'The clock was corrected by itself.' }
