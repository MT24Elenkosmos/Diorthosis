# Fault: example.com does not answer while every other site works, because the trouble is at the site or on the way to it and not on this computer.
# Area: internet
# Site: example.com
# Fixable: no
# Source: https://techcommunity.microsoft.com/discussions/windows11/i-cannot-go-on-specific-websites-/4398380
# Watch: 'rules ' + @((Get-Item HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules).Property).Count; Get-NetIPsecRule | ForEach-Object { 'connection rule ' + $_.DisplayName }
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
# The outage is imitated by asking the site's servers for a handshake that they never answer. Other addresses are not touched.
$ips = foreach ($try in 1..4) {
    Clear-DnsClientCache
    Resolve-DnsName -Name example.com -Type A | Where-Object IPAddress | ForEach-Object IPAddress
    Start-Sleep -Seconds 2
}
$nets = @($ips | ForEach-Object { ($_ -replace '\.\d+$', '.0') + '/24' } | Select-Object -Unique)
Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True
New-NetIPsecRule -DisplayName 'Upstream' -InboundSecurity Require -OutboundSecurity Require -RemoteAddress $nets -Profile Any | Out-Null
Start-Sleep -Seconds 5
