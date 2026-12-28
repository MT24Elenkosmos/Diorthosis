# Fault: Windows uses a proxy that no longer exists.
# Area: internet
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'; Set-ItemProperty $k ProxyServer '127.0.0.1:9999'; Set-ItemProperty $k ProxyEnable 1
