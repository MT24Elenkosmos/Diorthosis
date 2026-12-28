# Fault: No website opens because adware set an automatic proxy script that sends every site to a proxy that no longer runs.
# Area: internet
# Fixable: yes
# Source: https://www.bleepingcomputer.com/virus-removal/remove-autoconfigurl-browser-hijacker
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:ProgramData 'SearchHelper'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
@'
param($Sid)
$pac = 'function FindProxyForURL(url, host) { return "PROXY 127.0.0.1:18119"; }'
$body = [Text.Encoding]::ASCII.GetBytes($pac)
$end = (Get-Date).AddMinutes(40)
$web = New-Object Net.HttpListener
$web.Prefixes.Add('http://127.0.0.1:18120/')
$web.Start()
while ($true) {
    $left = [int]($end - (Get-Date)).TotalMilliseconds
    $wait = $web.BeginGetContext($null, $null)
    if ($left -le 0 -or -not $wait.AsyncWaitHandle.WaitOne($left)) { break }
    try {
        $answer = $web.EndGetContext($wait).Response
        $answer.ContentType = 'application/x-ns-proxy-autoconfig'
        $answer.Close($body, $true)
    } catch { }
}
Remove-ItemProperty -Path "Registry::HKEY_USERS\$Sid\Software\Microsoft\Windows\CurrentVersion\Internet Settings" -Name AutoConfigURL
'@ | Set-Content -Path "$dir\serve.ps1" -Encoding ASCII
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$run = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$dir\serve.ps1`" $sid"
Register-ScheduledTask -TaskName 'SearchHelper' -Action $run -User 'SYSTEM' -RunLevel Highest -Force | Out-Null
Start-ScheduledTask -TaskName 'SearchHelper'
$url = 'http://127.0.0.1:18120/proxy.pac'
foreach ($try in 1..30) {
    try { Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 5 | Out-Null; break } catch { Start-Sleep -Seconds 2 }
}
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
New-ItemProperty -Path $key -Name AutoConfigURL -Value $url -PropertyType String -Force | Out-Null
