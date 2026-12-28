# Finds out why web pages do not open. Looks only, changes nothing.
# -Site is the page the user complains about, for example www.wikipedia.org.
param([string]$Site)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

# The proxy that Windows chooses for a site, by address or by script, or nothing.
function Get-WebProxy([string]$name) {
    $proxy = [Net.WebRequest]::GetSystemWebProxy().GetProxy("https://$name")
    if ($proxy.Host -ne $name) { $proxy }
}
function Test-Web([string]$name) {
    $way = @{}
    if ($proxy = Get-WebProxy $name) { $way.Proxy = $proxy }   # without this, PowerShell goes round a dead proxy script, and a browser does not
    try { $null = Invoke-WebRequest "https://$name" -UseBasicParsing -DisableKeepAlive -TimeoutSec 10 @way; $true }
    catch {
        # An error page also means that the site answered, unless a machine in between wrote it.
        $answer = $_.Exception.Response
        [bool]$answer -and [int]$answer.StatusCode -notin 407, 502, 503, 504
    }
}

# www.microsoft.com is not in this list: it refuses programs on French and Arabic Windows.
$cause = 'None'
$items = @()
$Site  = ($Site.Trim() -replace '^\w+://').Split('/')[0]
$names  = @(@($Site, 'example.com', 'www.wikipedia.org', 'www.google.com') | Where-Object { $_ } | Select-Object -Unique)
$closed = @($names | Where-Object { -not (Test-Web $_) })
$all    = $closed.Count -eq $names.Count   # one closed site says little about this computer

if ($closed) {
    # The way out: adapters, addresses, route.
    $adapters = @(Get-NetAdapter -Physical | ForEach-Object {
        $key = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($_.InterfaceGuid)" -ErrorAction SilentlyContinue
        [pscustomobject]@{ Name = $_.Name; Index = $_.InterfaceIndex; TurnedOff = [int]$_.InterfaceAdminStatus -eq 2; Connected = [int]$_.InterfaceOperationalStatus -eq 1
                           ByHand = $key.EnableDHCP -eq 0 -and $key.IPAddress; NameServer = $key.NameServer }
    })
    $route    = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
    $vpn      = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0', '0.0.0.0/1' -ErrorAction SilentlyContinue | Where-Object InterfaceIndex -NotIn $adapters.Index | ForEach-Object InterfaceAlias)
    $direct   = $route -and ((Test-Port 1.1.1.1 443) -or (Test-Port 8.8.8.8 443))
    $gateway  = @($route | Where-Object { (Get-NetNeighbor -IPAddress $_.NextHop -ErrorAction SilentlyContinue).LinkLayerAddress -notin $null, '', '00-00-00-00-00-00' })
    $turnedOff = @($adapters | Where-Object TurnedOff | ForEach-Object Name)
    $byHand    = @($adapters | Where-Object { $_.Connected -and $_.ByHand } | ForEach-Object Name)

    # Lines of the hosts file that send a closed site to this computer itself, or to an address that is not its own.
    $hosts = @(Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" -ErrorAction SilentlyContinue | Where-Object {
        $address, $sites = ($_ -replace '#.*').Trim() -split '\s+'
        foreach ($name in @($sites | Where-Object { $_ -in $closed })) {
            $real = @(Resolve-DnsName $name -NoHostsFile -ErrorAction SilentlyContinue | ForEach-Object IPAddress)
            if ($address -match '^(127\.|0\.0\.0\.0$|::1?$)' -or ($real -and $address -notin $real)) { $true; break }
        }
    })
    $proxy = Get-WebProxy $closed[0]

    # Names: which closed sites cannot be found, and which rules send names to another server.
    $noName   = @($closed | Where-Object { -not (Resolve-DnsName $_ -Type A -ErrorAction SilentlyContinue) })
    $noNames  = $noName.Count -eq $names.Count
    $policies = @(Get-DnsClientNrptRule -ErrorAction SilentlyContinue | Where-Object {
        @($_.Namespace | Where-Object { $end = $_.Trim('.'); @($noName | Where-Object { -not $end -or ".$_".EndsWith(".$end") }) })
    } | ForEach-Object Name)
    $dnsByHand = @($adapters | Where-Object { $_.Connected -and -not $_.ByHand -and $_.NameServer } | ForEach-Object Name)

    # Firewall rules in use now that stop every program from reaching web pages or name servers.
    $addresses = @($closed | ForEach-Object { Resolve-DnsName $_ -ErrorAction SilentlyContinue } | ForEach-Object IPAddress)

    # Routes typed in by hand or left by a VPN that lead only these addresses another way.
    $routes = @($addresses | Where-Object { $_ -like '*.*' } | ForEach-Object { Find-NetRoute -RemoteIPAddress $_ -ErrorAction SilentlyContinue } |
        Where-Object { $_.DestinationPrefix -and $_.DestinationPrefix -notlike '0.0.0.0/*' -and [int]$_.Protocol -eq 3 } | ForEach-Object DestinationPrefix | Select-Object -Unique)

    $places = @(Get-NetConnectionProfile -ErrorAction SilentlyContinue | ForEach-Object { ('Public', 'Private', 'Domain')[[int]$_.NetworkCategory] })
    $blocks = @(Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True -Direction Outbound -Action Block -ErrorAction SilentlyContinue | Where-Object {
        $rule = $_; $program = $_ | Get-NetFirewallApplicationFilter; $port = $_ | Get-NetFirewallPortFilter; $to = @(($_ | Get-NetFirewallAddressFilter).RemoteAddress)
        $web  = $port.Protocol -in 'Any', 'TCP' -and @($port.RemotePort | Where-Object { $_ -in 'Any', '443' })
        $dns  = $port.Protocol -in 'Any', 'UDP' -and @($port.RemotePort | Where-Object { $_ -in 'Any', '53' }) -and $noNames
        $program.Program -eq 'Any' -and -not $program.Package -and ($_ | Get-NetFirewallServiceFilter).Service -eq 'Any' -and
        ("$($_.Profile)" -eq 'Any' -or @($places | Where-Object { "$($rule.Profile)" -match $_ })) -and
        ($web -or $dns) -and @($to | Where-Object { $_ -in 'Any', 'Internet' -or $_ -in $addresses })
    })
    $ownBlocks = @($blocks | Where-Object { "$($_.PolicyStoreSourceType)" -eq 'Local' } | ForEach-Object Name)
    $shut = @(Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction SilentlyContinue | Where-Object { $_.Name -in $places -and "$($_.Enabled)" -eq 'True' -and "$($_.DefaultOutboundAction)" -eq 'Block' } | ForEach-Object Name)

    if     ($all -and -not $route -and $turnedOff)          { $cause = 'AdapterOff'; $items = $turnedOff }
    elseif ($all -and -not $route -and -not @($adapters | Where-Object Connected)) { $cause = 'NotConnected' }
    elseif ($all -and -not $direct -and $vpn)               { $cause = 'VpnNotAnswering'; $items = $vpn }
    elseif ($all -and -not $gateway -and $byHand)           { $cause = 'AddressByHand'; $items = $byHand }
    elseif ($all -and -not $route)                          { $cause = 'NoAddress' }
    elseif ($hosts)                                         { $cause = 'BlockedInHostsFile'; $items = $hosts }
    elseif ($proxy -and -not (Test-Port $proxy.Host $proxy.Port)) { $cause = 'ProxyNotAnswering'; $items = @($proxy.Host) }
    elseif ($ownBlocks)                                     { $cause = 'FirewallRule'; $items = $ownBlocks }
    elseif ($policies)                                      { $cause = 'NamePolicy'; $items = $policies }
    elseif ($blocks -or ($all -and $shut))                  { $cause = 'FirewallClosed' }
    elseif ($direct -and $routes)                           { $cause = 'RouteByHand'; $items = $routes }
    elseif ($noNames -and $direct -and $dnsByHand)          { $cause = 'NameServerByHand'; $items = $dnsByHand }
    elseif ($noNames -and $direct)                          { $cause = 'NameServerNotAnswering' }
    elseif ($all -and -not $direct -and $gateway)           { $cause = 'NoInternetBehindRouter' }
    elseif ((& "$PSScriptRoot\..\clock\check.ps1").Healthy -eq $false) { $cause = 'ClockWrong' }
    elseif (-not $all)                                      { $cause = 'OnlySomeSites'; $items = $closed }
    else                                                    { $cause = 'Unknown' }
}

$message = @{
    None                   = 'Web pages open on this computer.'
    AdapterOff             = 'The network adapter is turned off.'
    NotConnected           = 'This computer is not connected. Check the cable or join the Wi-Fi network.'
    VpnNotAnswering        = "The internet of this computer goes through '$items' (a VPN or a virtual network), and that does not lead out. Disconnect it and try again."
    AddressByHand          = 'The network address was typed in by hand, and the router does not answer it. First check that the router is on. On an office computer, ask first.'
    NoAddress              = 'The computer got no address from the network.'
    BlockedInHostsFile     = 'The hosts file of Windows sends this site to a wrong place. On an office computer, ask first.'
    ProxyNotAnswering      = "Windows sends web pages through a proxy ($items) that does not answer. On an office computer, ask first."
    FirewallRule           = 'A firewall rule on this computer blocks web pages. On an office computer, ask first.'
    FirewallClosed         = 'The firewall of this computer blocks web pages, and that was set for the whole computer. The person who set it must decide, so this button changes nothing.'
    NamePolicy             = 'A rule on this computer, often left behind by a VPN, sends names to another server. On an office computer, ask first.'
    RouteByHand            = 'A fixed route on this computer, often left behind by a VPN, sends this site another way. On an office computer, ask first.'
    NameServerByHand       = 'The name server (DNS) was typed in by hand and does not answer. On an office computer, ask first.'
    NameServerNotAnswering = 'The name server (DNS) does not answer. Restart the router. If the address of this computer was typed in by hand, check the DNS address too.'
    NoInternetBehindRouter = 'The computer reaches the network, but the network has no internet. Restart the router, then call the provider.'
    ClockWrong             = 'The clock of the computer is wrong, so secure sites refuse it. Use the clock button.'
    OnlySomeSites          = 'Other sites open. The problem may be at the site itself, or in something this button does not see.'
    Unknown                = 'Web pages do not open, and this button does not know why.'
}[$cause]

# Every Windows user has his own proxy settings.
$me   = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$user = (Get-CimInstance Win32_ComputerSystem).UserName
if ($user -and $user -ne $me) { $message += " (Checked as ${me}: the proxy settings of $user were not seen.)" }

[pscustomobject]@{ Healthy = $cause -eq 'None'; Cause = $cause; Message = $message; Items = $items }
