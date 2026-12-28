# Fault: The Print Spooler was switched off and disabled, as advised during the PrintNightmare scare, and never switched on again; no program can print.
# Area: printer
# Fixable: yes
# Source: https://www.windowscentral.com/how-mitigate-print-spooler-printnightmare-vulnerability-windows-10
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

Set-Service -Name Spooler -StartupType Disabled
Stop-Service -Name Spooler -Force
Start-Sleep -Seconds 75   # Windows 11 can bring a stopped spooler back; a disabled one must stay down

$service = Get-Service -Name Spooler
if ($service.Status -ne 'Stopped' -or $service.StartType -ne 'Disabled') { throw "Not in place: $($service.Status), $($service.StartType)." }
if (Test-Page) { throw 'Not in place: a page still comes out.' }
