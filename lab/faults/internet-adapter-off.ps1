# Fault: The network adapter is turned off.
# Area: internet
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$a = (Get-NetIPConfiguration | Where-Object IPv4DefaultGateway).InterfaceAlias
Disable-NetAdapter -Name $a -Confirm:$false; Start-Sleep 5
