# Fault: Nothing opens because the internet box or the provider's line has stopped answering, while the computer, its cable and its settings are fine.
# Area: internet
# Fixable: no
# Source: https://support.microsoft.com/en-us/help/10741
# Watch: 'rules ' + @((Get-Item HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules).Property).Count; Get-NetIPsecRule | ForEach-Object { 'connection rule ' + $_.DisplayName }
# Undo: Get-NetIPsecRule | Remove-NetIPsecRule
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
# The outage is imitated by asking every other machine for a handshake that none of them answers. It ends by itself after 20 minutes.
$undo = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -Command "Remove-NetIPsecRule -DisplayName Upstream"'
$when = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(20)
Register-ScheduledTask -TaskName 'Upstream' -Action $undo -Trigger $when -User 'SYSTEM' -RunLevel Highest -Force | Out-Null
Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True
New-NetIPsecRule -DisplayName 'Upstream' -InboundSecurity Require -OutboundSecurity Require -Profile Any | Out-Null
Start-Sleep -Seconds 5
Clear-DnsClientCache
