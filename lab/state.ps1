# Lists the settings a button must leave alone. One line per setting.
$ErrorActionPreference = 'SilentlyContinue'
Get-CimInstance Win32_Service | Where-Object { $_.Name -notlike '*_*' } | ForEach-Object { "service $($_.Name) $($_.StartMode)" }
'Spooler', 'Audiosrv', 'AudioEndpointBuilder' | ForEach-Object { "running $_ $((Get-Service $_).Status)" }
# From the registry, because it can also be read while the print service is off. Attributes hold the default and offline marks.
Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers' | ForEach-Object { $printer = Get-ItemProperty $_.PSPath
    "printer $($_.PSChildName) port=$($printer.Port)"; "printer $($_.PSChildName) marks=$($printer.Attributes)"; "printer $($_.PSChildName) hours=$($printer.StartTime)-$($printer.UntilTime)" }
"printer by default=$((Get-ItemProperty 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Windows').Device)"
Get-NetAdapter -Physical | ForEach-Object { "adapter $($_.Name) admin=$([int]$_.InterfaceAdminStatus)"
    $key = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($_.InterfaceGuid)"
    "address $($_.Name) dhcp=$($key.EnableDHCP) dns=$($key.NameServer)" }
$proxy = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
"proxy on=$($proxy.ProxyEnable)"; "proxy script=$($proxy.AutoConfigURL)"; "proxy server=$($proxy.ProxyServer)"
Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" | ForEach-Object { ($_ -replace '#.*').Trim() } | Where-Object { $_ } | ForEach-Object { "hosts $_" }
Get-DnsClientNrptRule | ForEach-Object { "nrpt $($_.Namespace) $($_.NameServers)" }
Get-NetFirewallProfile | ForEach-Object { "firewall $($_.Name) $($_.Enabled) out=$($_.DefaultOutboundAction -replace 'NotConfigured', 'Allow')" }   # the same thing to Windows
"firewall rules on $(@(Get-NetFirewallRule -Enabled True -Direction Outbound -Action Block).Count)"
"zone $((Get-TimeZone).Id)"
