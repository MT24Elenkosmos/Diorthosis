# Fault: Wikipedia does not open while other sites work, because a removed VPN program left fixed routes that lead its addresses nowhere.
# Area: internet
# Site: www.wikipedia.org
# Fixable: yes
# Source: https://learn.microsoft.com/en-us/troubleshoot/windows-client/networking/incorrect-default-gateways-in-persistent-routes
# Watch: Get-NetRoute -PolicyStore PersistentStore | ForEach-Object { 'route ' + $_.DestinationPrefix + ' ' + $_.NextHop }
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$nets = @('208.80.152.0/22', '198.35.26.0/23', '185.15.56.0/22', '91.198.174.0/24', '103.102.166.0/24', '195.200.68.0/24')
$nets += Resolve-DnsName -Name www.wikipedia.org -Type A | Where-Object IPAddress | ForEach-Object { "$($_.IPAddress)/32" }
$main = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
$loop = Get-NetIPInterface -AddressFamily IPv4 | Where-Object InterfaceAlias -like 'Loopback*' | Select-Object -First 1
foreach ($net in ($nets | Select-Object -Unique)) {
    try {
        New-NetRoute -DestinationPrefix $net -InterfaceIndex $loop.ifIndex -NextHop '0.0.0.0' -RouteMetric 1 -ErrorAction Stop | Out-Null
    } catch {
        New-NetRoute -DestinationPrefix $net -InterfaceIndex $main.InterfaceIndex -NextHop '10.8.0.1' -RouteMetric 1 | Out-Null
    }
}
Start-Sleep -Seconds 3
