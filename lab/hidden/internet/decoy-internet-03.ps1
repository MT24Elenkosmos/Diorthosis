# Fault: An office laptop used at home keeps the office's automatic proxy script, which cannot be reached here, and an old proxy address that is switched off, so Windows goes online directly and every site opens.
# Area: healthy
# Fixable: yes
# Source: https://thewindowsclub.com/proxy-auto-config-pac-files
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
New-ItemProperty -Path $key -Name ProxyServer -Value 'proxy.office.example:8080' -PropertyType String -Force | Out-Null
New-ItemProperty -Path $key -Name ProxyOverride -Value '*.office.example;<local>' -PropertyType String -Force | Out-Null
New-ItemProperty -Path $key -Name ProxyEnable -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $key -Name AutoConfigURL -Value 'http://proxy.office.example/proxy.pac' -PropertyType String -Force | Out-Null
