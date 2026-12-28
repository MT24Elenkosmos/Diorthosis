# Fault: The hosts file blocks one site.
# Area: internet
# Site: www.wikipedia.org
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Add-Content "$env:SystemRoot\System32\drivers\etc\hosts" "`r`n127.0.0.1 www.wikipedia.org"; Clear-DnsClientCache
