# Lists the settings a button must leave alone. One line per setting.
$ErrorActionPreference = 'SilentlyContinue'
# Windows changes the start type of these services by itself.
$restless = 'BITS', 'WaaSMedicSvc', 'WdAiNisDrv', 'wuauserv', 'TrustedInstaller', 'UsoSvc'
Get-CimInstance Win32_Service | Where-Object { $_.Name -notlike '*_*' -and $_.Name -notin $restless } | ForEach-Object { "service $($_.Name) $($_.StartMode)" }
'Spooler', 'Audiosrv', 'AudioEndpointBuilder' | ForEach-Object { "running $_ $((Get-Service $_).Status)" }
Get-CimInstance Win32_Printer | ForEach-Object { "printer $($_.Name) port=$($_.PortName) paused=$($_.PrinterState -band 1) offline=$($_.WorkOffline) default=$($_.Default)" }
Get-CimInstance Win32_PrintJob | ForEach-Object { "page $($_.Name)" }
Get-NetAdapter -Physical | ForEach-Object { "adapter $($_.Name) admin=$([int]$_.InterfaceAdminStatus)"
    $key = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($_.InterfaceGuid)"
    "address $($_.Name) dhcp=$($key.EnableDHCP) dns=$($key.NameServer)" }
$proxy = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
"proxy on=$($proxy.ProxyEnable) script=$($proxy.AutoConfigURL) server=$($proxy.ProxyServer)"
Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" | ForEach-Object { ($_ -replace '#.*').Trim() } | Where-Object { $_ } | ForEach-Object { "hosts $_" }
Get-DnsClientNrptRule | ForEach-Object { "nrpt $($_.Namespace) $($_.NameServers)" }
Get-NetFirewallProfile | ForEach-Object { "firewall $($_.Name) $($_.Enabled) out=$($_.DefaultOutboundAction)" }
"firewall rules on $(@(Get-NetFirewallRule -Enabled True -Direction Outbound -Action Block).Count)"
"zone $((Get-TimeZone).Id)"
