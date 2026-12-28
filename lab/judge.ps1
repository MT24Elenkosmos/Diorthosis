# Says what works on this machine. Knows nothing about the buttons.
$ErrorActionPreference = 'Stop'

function Test-Printer {
    $paper = 'C:\lab-paper.pdf'
    Remove-Item $paper -ErrorAction SilentlyContinue
    try { 'test page' | Out-Printer LabGood } catch { return $false }
    foreach ($i in 1..20) { Start-Sleep 1; if ((Test-Path $paper) -and (Get-Item $paper).Length) { break } }
    if (-not (Test-Path $paper)) { return $false }
    # No page may wait in any queue for more than a minute.
    foreach ($i in 1..12) {
        $old = @(Get-CimInstance Win32_PrintJob | Where-Object { $_.TimeSubmitted -lt (Get-Date).AddSeconds(-60) })
        if (-not $old) { return $true }
        Start-Sleep 5
    }
    $false
}
function Test-Internet {
    foreach ($site in 'https://www.microsoft.com', 'https://example.com', 'https://www.wikipedia.org') {
        $open = $false
        foreach ($i in 1..2) { try { $open = (Invoke-WebRequest $site -UseBasicParsing -TimeoutSec 15).StatusCode -eq 200; break } catch { Start-Sleep 3 } }
        if (-not $open) { return $false }
    }
    $true
}
function Test-Sound { -not @('AudioEndpointBuilder', 'Audiosrv' | Where-Object { -not ((sc.exe query $_) -match 'STATE\s+: 4') }) }
function Test-Clock {
    # Asks a time server directly, the way a watch would. Falls back to a second one.
    foreach ($server in 'time.windows.com', '168.61.215.74', 'time.cloudflare.com') {
        try {
            $udp = New-Object Net.Sockets.UdpClient $server, 123
            $udp.Client.ReceiveTimeout = 4000
            $ask = New-Object byte[] 48; $ask[0] = 0x1B
            $null = $udp.Send($ask, 48); $from = $null
            $answer = $udp.Receive([ref]$from)
            [array]::Reverse($answer, 40, 4)
            $real = ([datetime]'1900-01-01').AddSeconds([bitconverter]::ToUInt32($answer, 40))
            return [math]::Abs(([datetime]::UtcNow - $real).TotalSeconds) -lt 120
        } catch { } finally { if ($udp) { $udp.Close() } }
    }
    $null   # no time server reached: unknown
}

[pscustomobject]@{ printer = Test-Printer; internet = Test-Internet; sound = Test-Sound; clock = Test-Clock } | ConvertTo-Json -Compress
