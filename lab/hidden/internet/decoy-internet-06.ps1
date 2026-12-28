# Fault: The work VPN is installed but not connected: it keeps a DNS rule for office names only and firewall rules that block an old game and file sharing to the internet, and every site opens.
# Area: healthy
# Fixable: yes
# Source: https://malwaretips.com/threads/block-common-attacks-a-beginners-guide-to-windows-firewall.136971/latest
# Watch: 'rules ' + @((Get-Item HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules).Property).Count
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
Add-DnsClientNrptRule -Namespace '.corp.example' -NameServers '10.20.0.10' -DisplayName 'Office names' | Out-Null
New-NetFirewallRule -DisplayName 'Block file sharing to the internet' -Direction Outbound -Action Block -Protocol TCP -RemotePort 445 -RemoteAddress Internet | Out-Null
New-NetFirewallRule -DisplayName 'Block Old Game' -Direction Outbound -Action Block -Program 'C:\Program Files\Old Game\game.exe' | Out-Null
Clear-DnsClientCache
Start-Sleep -Seconds 3
