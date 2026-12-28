# Looks at how web pages and the checks behave with French and Arabic formats. Not a fault, not a test.
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Continue'
$try = {
    "agent: $([Microsoft.PowerShell.Commands.PSUserAgent].GetProperty('UserAgent','Static,NonPublic,Public').GetValue($null))"
    foreach ($site in 'https://www.microsoft.com', 'https://example.com', 'https://www.wikipedia.org', 'https://www.google.com') {
        foreach ($how in 'plain', 'nokeep', 'agent', 'first') {
            $more = @{ plain = @{}; nokeep = @{ DisableKeepAlive = $true }; agent = @{ UserAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)' }; first = @{ MaximumRedirection = 0; ErrorAction = 'SilentlyContinue' } }[$how]
            $clock = [Diagnostics.Stopwatch]::StartNew()
            try { $r = Invoke-WebRequest $site -UseBasicParsing -TimeoutSec 15 @more; $say = "$($r.StatusCode) to=$($r.Headers.Location)" } catch { $say = "FAIL $($_.Exception.GetType().Name) $($_.Exception.Status) $($_.Exception.Message) code=$([int]$_.Exception.Response.StatusCode)" }
            "{0,-28}{1,-7}{2,6} ms {3}" -f $site, $how, $clock.ElapsedMilliseconds, $say
        }
    }
    [Net.HttpWebRequest]$q = [Net.WebRequest]::Create('https://www.microsoft.com'); $q.Method = 'HEAD'; try { $a = $q.GetResponse(); "head $([int]$a.StatusCode) $($a.ResponseUri)" } catch { "head FAIL $($_.Exception.Message)" }
}
foreach ($culture in 'en-US', 'fr-FR', 'fr-MA', 'ar-MA', 'ar-SA') {
    "== $culture"; Set-Culture $culture
    powershell -NoProfile -Command $try
    foreach ($name in 'printer', 'internet', 'sound', 'clock') { "$name $(powershell -NoProfile -ExecutionPolicy Bypass -Command "& '$PWD\buttons\$name\check.ps1' | ConvertTo-Json -Compress")" }
}
exit 0
