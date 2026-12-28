# Fault: A VPN that is gone left a name rule behind.
# Area: internet
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Add-DnsClientNrptRule -Namespace '.' -NameServers 192.0.2.53; Clear-DnsClientCache
