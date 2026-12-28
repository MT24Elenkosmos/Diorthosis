# Fault: Wikipedia does not open while other sites work, because a line in the hosts file sends its name to the computer itself.
# Area: internet
# Site: www.wikipedia.org
# Fixable: yes
# Source: https://support.mozilla.org/en-US/questions/858439
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$hosts = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
Add-Content -Path $hosts -Encoding ASCII -Value @('', '127.0.0.1 www.wikipedia.org', '127.0.0.1 wikipedia.org')
Clear-DnsClientCache
