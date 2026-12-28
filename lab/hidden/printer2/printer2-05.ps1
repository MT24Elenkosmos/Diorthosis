# Fault: Removed Lexmark software left its helper service in the list of services the Print Spooler waits for, so the spooler refuses to start and nothing prints.
# Area: printer
# Fixable: yes
# Source: https://forums.tomshardware.com/threads/print-spooler-will-not-start-error-1068-can-not-start-lexbce-server.1019839
# Watch: (Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\Spooler).DependOnService -join ' '
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

function Test-Page([string]$Name = 'LabGood') {  # a real page: does it reach the paper?
    $start = Get-Date
    try { 'Test page' | Out-Printer -Name $Name } catch { return $false }
    foreach ($second in 1..25) {
        Start-Sleep -Seconds 1
        $paper = Get-Item -Path 'C:\lab-paper.pdf' -ErrorAction SilentlyContinue
        if ($paper -and $paper.Length -gt 0 -and $paper.LastWriteTime -ge $start) { return $true }
    }
    return $false
}

$key = 'HKLM:\SYSTEM\CurrentControlSet\Services\Spooler'
$needs = @((Get-ItemProperty -Path $key).DependOnService | Where-Object { $_ }) + 'LexBceS'
& "$env:SystemRoot\System32\sc.exe" config Spooler depend= ($needs -join '/') | Out-Null
if ($LASTEXITCODE -ne 0) { throw "sc.exe answered $LASTEXITCODE." }
Stop-Service -Name Spooler -Force
Start-Sleep -Seconds 75   # Windows 11 can bring a stopped spooler back; this one must not be able to

try { Start-Service -Name Spooler } catch { Write-Host "As wanted, it does not start: $_" }
if ((Get-Service -Name Spooler).Status -ne 'Stopped') { throw 'Not in place: the spooler runs.' }
if ((Get-ItemProperty -Path $key).DependOnService -notcontains 'LexBceS') { throw 'Not in place: the entry is missing.' }
if (Test-Page) { throw 'Not in place: a page still comes out.' }
