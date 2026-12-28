# Fault: No website opens because Windows still sends everything to a local proxy left by a program that is no longer running.
# Area: internet
# Fixable: yes
# Source: https://answers.microsoft.com/en-us/windows/forum/all/the-proxy-server-isnt-responding-error/b9f20e86-d993-4ab6-9ad1-8a8c1be3c775
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
New-ItemProperty -Path $key -Name ProxyServer -Value '127.0.0.1:8888' -PropertyType String -Force | Out-Null
New-ItemProperty -Path $key -Name ProxyOverride -Value '<local>' -PropertyType String -Force | Out-Null
New-ItemProperty -Path $key -Name ProxyEnable -Value 1 -PropertyType DWord -Force | Out-Null
