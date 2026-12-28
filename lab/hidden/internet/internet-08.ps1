# Fault: Nothing opens because adware left a dead proxy behind, and once that is gone example.com still fails because the adware also redirected it in the hosts file.
# Area: internet
# Fixable: yes
# Source: https://www.malwarebytes.com/blog/news/2017/05/adware-the-series-part-2
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$hosts = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
Add-Content -Path $hosts -Encoding ASCII -Value @('', '203.0.113.7 example.com', '203.0.113.7 www.example.com')
Clear-DnsClientCache
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
New-ItemProperty -Path $key -Name ProxyServer -Value 'http=127.0.0.1:18118;https=127.0.0.1:18118' -PropertyType String -Force | Out-Null
New-ItemProperty -Path $key -Name ProxyEnable -Value 1 -PropertyType DWord -Force | Out-Null
