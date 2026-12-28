# Fault: The hosts file holds a home storage box and a list of advertising servers blocked on purpose, and every site opens.
# Area: healthy
# Fixable: yes
# Source: https://github.com/StevenBlack/hosts
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$hosts = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
$ads = 'ad.doubleclick.net', 'pagead2.googlesyndication.com', 'www.googleadservices.com', 'adservice.google.com', 'ads.yahoo.com',
    'static.ads-twitter.com', 'cdn.taboola.com', 'widgets.outbrain.com', 'ads.pubmatic.com', 'ib.adnxs.com', 'cdn.adsafeprotected.com'
$lines = @('', '# Home', '192.168.1.20 nas.home nas', '# Advertising off') + ($ads | ForEach-Object { "0.0.0.0 $_" })
Add-Content -Path $hosts -Encoding ASCII -Value $lines
Clear-DnsClientCache
