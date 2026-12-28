# Fault: The Microsoft site does not open while other sites work, because a removed work VPN left a rule that sends that name to the VPN's own DNS server.
# Area: internet
# Site: www.microsoft.com
# Fixable: yes
# Source: https://community.fortinet.com/forticlient-4/resolving-sticky-dns-issues-with-forticlient-7-4-8-for-windows-231359
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
Add-DnsClientNrptRule -Namespace '.microsoft.com' -NameServers '10.8.0.1' -DisplayName 'Work VPN' | Out-Null
sc.exe control dnscache paramchange | Out-Null
Start-Sleep -Seconds 5
Clear-DnsClientCache
$global:LASTEXITCODE = 0
