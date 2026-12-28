# Fault: A careful office switched off extra services it does not need (their names speak of printers, audio, time zone and network) and blocks outgoing mail on port 25; printing, internet, sound and clock all work.
# Area: healthy
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/windows-server/security/windows-services/security-guidelines-for-disabling-system-services-in-windows-server
# Watch: 'rules ' + @((Get-Item HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules).Property).Count
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

# Printer extensions, audio/video streaming quality, automatic time zone, network discovery.
$names = 'PrintNotify', 'QWAVE', 'tzautoupdate', 'upnphost', 'SSDPSRV', 'lltdsvc'
foreach ($name in $names) {
    # Not every system has all of them.
    if (Get-Service -Name $name -ErrorAction SilentlyContinue) {
        Stop-Service -Name $name -Force -ErrorAction SilentlyContinue
        Set-Service -Name $name -StartupType Disabled -ErrorAction SilentlyContinue
    }
}
$off = @(Get-Service -Name $names -ErrorAction SilentlyContinue | Where-Object StartType -eq 'Disabled')
if ($off.Count -lt 4) { throw 'Too few of the services could be switched off.' }

New-NetFirewallRule -DisplayName 'Block direct mail sending' -Direction Outbound -Protocol TCP -RemotePort 25 -Action Block | Out-Null
