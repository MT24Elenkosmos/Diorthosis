# Fixes what check.ps1 found, one cause after another. Asks before every change.
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param([string]$Site)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

function Wait-Route {
    foreach ($i in 1..30) { Start-Sleep 1; if (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue) { break } }
    Start-Sleep 3
}

$tried = @()
while ($true) {
    $found = Get-Finding "$PSScriptRoot\check.ps1" $Site
    if ($found.Healthy -or $found.Cause -in $tried) { return $found }
    $tried += $found.Cause

    switch ($found.Cause) {
        'AdapterOff' {
            foreach ($name in $found.Items) {
                if ($PSCmdlet.ShouldProcess($name, 'Turn on the network adapter')) { Enable-NetAdapter -Name $name -Confirm:$false; Wait-Route }
            }
        }
        'NoAddress' {
            if ($PSCmdlet.ShouldProcess('the network', 'Ask for a new address')) { ipconfig /renew | Out-Null; Wait-Route }
        }
        'AddressByHand' {
            foreach ($name in $found.Items) {
                if ($PSCmdlet.ShouldProcess($name, 'Get the address and the name server automatically')) {
                    netsh interface ipv4 set address name="$name" source=dhcp | Out-Null
                    netsh interface ipv4 set dnsservers name="$name" source=dhcp | Out-Null
                    Wait-Route
                }
            }
        }
        'BlockedInHostsFile' {
            $file = "$env:SystemRoot\System32\drivers\etc\hosts"
            foreach ($line in $found.Items) {
                if ($PSCmdlet.ShouldProcess("hosts file line '$line'", 'Switch off')) {
                    [IO.File]::WriteAllLines($file, @(Get-Content $file | ForEach-Object { if ($_ -eq $line) { "# $_" } else { $_ } }))
                }
            }
        }
        'ProxyNotAnswering' {
            if ($PSCmdlet.ShouldProcess("proxy $($found.Items)", 'Stop using')) {
                $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
                Set-ItemProperty $key -Name ProxyEnable -Value 0
                Remove-ItemProperty $key -Name AutoConfigURL -ErrorAction SilentlyContinue
            }
        }
        'FirewallRule' {
            foreach ($name in $found.Items) {
                if ($PSCmdlet.ShouldProcess("firewall rule '$((Get-NetFirewallRule -Name $name).DisplayName)'", 'Switch off')) { Disable-NetFirewallRule -Name $name }
            }
        }
        'NamePolicy' {
            foreach ($name in $found.Items) {
                if ($PSCmdlet.ShouldProcess("name rule for $((Get-DnsClientNrptRule -Name $name).Namespace)", 'Delete')) { Remove-DnsClientNrptRule -Name $name -Force }
            }
            Clear-DnsClientCache
        }
        'NameServerByHand' {
            foreach ($name in $found.Items) {
                if ($PSCmdlet.ShouldProcess($name, 'Get the name server automatically')) {
                    Set-DnsClientServerAddress -InterfaceAlias $name -ResetServerAddresses
                    Clear-DnsClientCache
                }
            }
        }
    }
}
