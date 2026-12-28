# Fault: The computer has a fixed address with the right router and DNS server instead of an automatic one, as small offices often do, and every site opens.
# Area: healthy
# Fixable: yes
# Source: https://www.omadanetworks.com/baltic/support/faq/376/faq-14.html
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$main = Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1
$i = $main.InterfaceIndex
$ip = $main.IPv4Address | Select-Object -First 1
$router = ($main.IPv4DefaultGateway | Select-Object -First 1).NextHop
$dns = @((Get-DnsClientServerAddress -InterfaceIndex $i -AddressFamily IPv4).ServerAddresses)
$bits = ('1' * $ip.PrefixLength).PadRight(32, '0')
$mask = (0..3 | ForEach-Object { [Convert]::ToInt32($bits.Substring($_ * 8, 8), 2) }) -join '.'
netsh.exe interface ipv4 set address name=$i source=static address=$($ip.IPAddress) mask=$mask gateway=$router | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'The address could not be set.' }
Set-DnsClientServerAddress -InterfaceIndex $i -ServerAddresses $dns
Clear-DnsClientCache
Start-Sleep -Seconds 10
$global:LASTEXITCODE = 0
