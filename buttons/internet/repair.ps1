# Fixes what check.ps1 found, one cause after another. Asks before every change.
#Requires -RunAsAdministrator
param([string]$Site, [switch]$Yes)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

function Wait-Route {
    foreach ($i in 1..30) { Start-Sleep 1; if (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue) { Start-Sleep 3; return $true } }
    $false
}

Repair-Computer "$PSScriptRoot\check.ps1" -site $Site -fixes @{
    AdapterOff = {
        param($names)
        foreach ($name in $names) { if (Confirm-Step "Turn on the network adapter '$name'?") { Enable-NetAdapter -Name $name -Confirm:$false; $null = Wait-Route } }
    }
    NoAddress = {
        if (Confirm-Step 'Ask the network for a new address?') { ipconfig /renew | Out-Null; $null = Wait-Route }
    }
    AddressByHand = {
        param($names)
        foreach ($name in $names) {
            $old = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$((Get-NetAdapter -Name $name).InterfaceGuid)"
            Write-Host "Now: address $($old.IPAddress), mask $($old.SubnetMask), router $($old.DefaultGateway), DNS $($old.NameServer)"
            if (Confirm-Step "Let the network choose the address and the DNS of '$name'? If no address comes, the old ones are put back.") {
                netsh interface ipv4 set address name="$name" source=dhcp | Out-Null
                netsh interface ipv4 set dnsservers name="$name" source=dhcp | Out-Null
                if (-not (Wait-Route)) {
                    netsh interface ipv4 set address name="$name" static $old.IPAddress[0] $old.SubnetMask[0] $old.DefaultGateway | Out-Null
                    if ($old.NameServer) { Set-DnsClientServerAddress -InterfaceAlias $name -ServerAddresses ($old.NameServer -split '[, ]+') }
                    throw 'no address came from the network. The old settings are back.'
                }
            }
        }
    }
    BlockedInHostsFile = {
        param($lines)
        $file = "$env:SystemRoot\System32\drivers\etc\hosts"
        foreach ($line in $lines) {
            if (Confirm-Step "Switch off this line of the hosts file: '$line'?") {
                [IO.File]::WriteAllLines($file, @(Get-Content $file | ForEach-Object { if ($_ -eq $line) { "# $_" } else { $_ } }))
            }
        }
    }
    ProxyNotAnswering = {
        param($proxy)
        $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
        $now = Get-ItemProperty $key
        if ($now.ProxyEnable -and $now.ProxyServer -match [regex]::Escape($proxy)) {
            if (Confirm-Step "Stop using the proxy '$($now.ProxyServer)'? Its address stays saved.") { Set-ItemProperty $key ProxyEnable 0 }
        }
        elseif ($now.AutoConfigURL -and (Confirm-Step "Stop using the proxy script '$($now.AutoConfigURL)'? Its address stays saved as AutoConfigURL_off.")) {
            Set-ItemProperty $key AutoConfigURL_off $now.AutoConfigURL
            Remove-ItemProperty $key AutoConfigURL
        }
    }
    FirewallRule = {
        param($names)
        foreach ($name in $names) { if (Confirm-Step "Switch off the firewall rule '$((Get-NetFirewallRule -Name $name).DisplayName)'?") { Disable-NetFirewallRule -Name $name } }
    }
    NamePolicy = {
        param($names)
        foreach ($name in $names) {
            $rule = Get-DnsClientNrptRule -Name $name
            if (Confirm-Step "Delete the rule that asks $($rule.NameServers) for '$($rule.Namespace)'?") { Remove-DnsClientNrptRule -Name $name -Force }
        }
        Clear-DnsClientCache
    }
    RouteByHand = {
        param($prefixes)
        # Behind one route there is often a wider one for the same site, so look again after each.
        foreach ($i in 1..10) {
            foreach ($prefix in $prefixes) {
                $route = Get-NetRoute -DestinationPrefix $prefix | Select-Object -First 1
                if (-not (Confirm-Step "Delete the route to $prefix over '$($route.InterfaceAlias)', next stop $($route.NextHop)? Write this line down if you may need it again.")) { return }
                Remove-NetRoute -DestinationPrefix $prefix -Confirm:$false
            }
            $found = Get-Finding "$PSScriptRoot\check.ps1" $Site
            if ($found.Cause -ne 'RouteByHand') { return }
            $prefixes = $found.Items
        }
    }
    NameServerByHand = {
        param($names)
        foreach ($name in $names) {
            $old = (Get-DnsClientServerAddress -InterfaceAlias $name -AddressFamily IPv4).ServerAddresses
            if (Confirm-Step "Let the network choose the DNS of '$name'? Now it is $old.") { Set-DnsClientServerAddress -InterfaceAlias $name -ResetServerAddresses; Clear-DnsClientCache }
        }
    }
}
