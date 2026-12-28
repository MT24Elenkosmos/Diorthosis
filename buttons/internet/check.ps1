# Finds out why web pages do not open. Looks only, changes nothing.
# -Site is the page the user complains about, for example www.wikipedia.org.
param([string]$Site)
$ErrorActionPreference = 'Stop'

function Test-Web([string]$name) {
    try { $null = Invoke-WebRequest "https://$name" -UseBasicParsing -DisableKeepAlive -TimeoutSec 10; $true }
    catch { [bool]$_.Exception.Response }   # an error page also means that the site answered
}
function Test-Port([string]$address, [int]$port) {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.ConnectAsync($address, $port).Wait(4000) } catch { $false } finally { $client.Close() }
}

$cause = 'None'
$items = @()
$names = @(@($Site, 'www.microsoft.com', 'example.com', 'www.wikipedia.org') | Where-Object { $_ } | Select-Object -Unique)
$closed = @($names | Where-Object { -not (Test-Web $_) })

if ($closed) {
    $route    = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
    $adapters = @(Get-NetAdapter -Physical)
    $manual   = @(Get-NetIPInterface -AddressFamily IPv4 -Dhcp Disabled -ErrorAction SilentlyContinue | Where-Object InterfaceIndex -In $adapters.InterfaceIndex | ForEach-Object InterfaceAlias)
    $direct   = $route -and ((Test-Port 1.1.1.1 443) -or (Test-Port 8.8.8.8 443))
    $gateway  = @($route | Where-Object { (Get-NetNeighbor -IPAddress $_.NextHop -ErrorAction SilentlyContinue).LinkLayerAddress -notin $null, '', '00-00-00-00-00-00' })

    $hosts    = @(Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" | Where-Object { @(($_ -replace '#.*') -split '\s+' | Select-Object -Skip 1 | Where-Object { $_ -in $closed }) })
    $proxy    = [Net.WebRequest]::GetSystemWebProxy().GetProxy("https://$($closed[0])")
    $noName   = @($closed | Where-Object { -not (Resolve-DnsName $_ -Type A -ErrorAction SilentlyContinue) })
    $policies = @(Get-DnsClientNrptRule | Where-Object { @($_.Namespace | Where-Object { $rule = $_; $closed | Where-Object { ".$_".EndsWith(".$($rule.Trim('.'))") -or $rule -eq '.' } }) } | ForEach-Object Name)
    $dnsByHand = @(foreach ($a in $adapters) {
        $key = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($a.InterfaceGuid)" -ErrorAction SilentlyContinue
        if ($key.NameServer) { $a.InterfaceAlias }
    })

    # Firewall rules that block web pages or names for every program.
    $addresses = @($closed | ForEach-Object { Resolve-DnsName $_ -ErrorAction SilentlyContinue } | ForEach-Object IPAddress)
    $blocks = @(Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True -Direction Outbound -Action Block -ErrorAction SilentlyContinue | Where-Object {
        $to = @(($_ | Get-NetFirewallAddressFilter).RemoteAddress); $port = @(($_ | Get-NetFirewallPortFilter).RemotePort)
        ($_ | Get-NetFirewallApplicationFilter).Program -eq 'Any' -and
        ($to -contains 'Any' -or $to -contains 'Internet' -or @($to | Where-Object { $_ -in $addresses })) -and
        ($port -contains 'Any' -or $port -contains '443' -or $port -contains '53')
    } | ForEach-Object Name)
    $profiles = @(Get-NetFirewallProfile -PolicyStore ActiveStore | Where-Object { "$($_.Enabled)" -eq 'True' -and "$($_.DefaultOutboundAction)" -eq 'Block' } | ForEach-Object Name)

    if (-not $route -and ($items = @($adapters | Where-Object { [int]$_.InterfaceAdminStatus -eq 2 } | ForEach-Object InterfaceAlias))) { $cause = 'AdapterOff' }
    elseif (-not $route -and -not @($adapters | Where-Object { [int]$_.InterfaceOperationalStatus -eq 1 })) { $cause = 'NotConnected' }
    elseif (-not $gateway -and $manual) { $cause = 'AddressByHand'; $items = $manual }
    elseif (-not $route)  { $cause = 'NoAddress' }
    elseif ($hosts)       { $cause = 'BlockedInHostsFile'; $items = $hosts }
    elseif ($proxy.Host -ne $closed[0] -and -not (Test-Port $proxy.Host $proxy.Port)) { $cause = 'ProxyNotAnswering'; $items = @("$($proxy.Host):$($proxy.Port)") }
    elseif ($blocks)      { $cause = 'FirewallRule'; $items = $blocks }
    elseif ($noName -and $policies) { $cause = 'NamePolicy'; $items = $policies }
    elseif ($profiles)    { $cause = 'FirewallClosed'; $items = $profiles }
    elseif ($noName -and $direct -and $dnsByHand) { $cause = 'NameServerByHand'; $items = $dnsByHand }
    elseif ($noName -and $direct) { $cause = 'NameServerNotAnswering' }
    elseif (-not $direct -and $gateway) { $cause = 'NoInternetBehindRouter' }
    elseif ((& "$PSScriptRoot\..\clock\check.ps1").Healthy -eq $false) { $cause = 'ClockWrong' }
    elseif ($closed.Count -lt $names.Count) { $cause = 'OnlySomeSites'; $items = $closed }
    else { $cause = 'Unknown' }
}

$message = @{
    None                   = 'Web pages open on this computer.'
    AdapterOff             = 'The network adapter is turned off.'
    NotConnected           = 'This computer is not connected. Check the cable or join the Wi-Fi network.'
    AddressByHand          = 'The network address was typed in by hand and does not work here. On an office computer, ask first.'
    NoAddress              = 'The computer got no address from the network.'
    BlockedInHostsFile     = 'The hosts file of Windows sends this site to a wrong place.'
    ProxyNotAnswering      = 'Windows sends web pages through a proxy that does not answer. On an office computer, ask first.'
    FirewallRule           = 'A firewall rule on this computer blocks web pages. On an office computer, ask first.'
    FirewallClosed         = 'The firewall of this computer blocks everything that goes out. The person who set it must decide, so this button changes nothing.'
    NamePolicy             = 'A rule on this computer, often left behind by a VPN, sends names to another server. On an office computer, ask first.'
    NameServerByHand       = 'The name server (DNS) was typed in by hand and does not answer. On an office computer, ask first.'
    NameServerNotAnswering = 'The name server (DNS) of the network does not answer. Restart the router.'
    NoInternetBehindRouter = 'The computer reaches the network, but the network has no internet. Restart the router, then call the provider.'
    ClockWrong             = 'The clock of the computer is wrong, so secure sites refuse it. Use the clock button.'
    OnlySomeSites          = 'Other sites open. The problem may be at the site itself, or in something this button does not see.'
    Unknown                = 'Web pages do not open, and this button does not know why.'
}[$cause]

[pscustomobject]@{ Healthy = $cause -eq 'None'; Cause = $cause; Message = $message; Items = $items }
