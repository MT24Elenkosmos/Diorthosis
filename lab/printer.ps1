# Breaks printing on a throw-away test machine, then lets the button find and fix it.
# Never run this on a real computer.
$ErrorActionPreference = 'Stop'
if (-not $env:GITHUB_ACTIONS) { throw 'This script breaks printing on purpose. It runs only on a GitHub test machine.' }

$paper  = 'C:\lab-paper.pdf'
$button = "$PSScriptRoot\..\buttons\printer"

# One printer that works (it prints to a file) and one that never answers.
Add-PrinterPort -Name $paper
Add-PrinterPort -Name LabNoAnswer -PrinterHostAddress 192.0.2.1
Add-Printer -Name LabGood -DriverName 'Microsoft Print To PDF' -PortName $paper
Add-Printer -Name LabDead -DriverName 'Microsoft Print To PDF' -PortName LabNoAnswer

# The judge: does a real page come out? It does not ask the button.
function Test-Page {
    Remove-Item $paper -ErrorAction SilentlyContinue
    try { 'test page' | Out-Printer LabGood } catch { return $false }
    foreach ($i in 1..20) {
        Start-Sleep 1
        if ((Test-Path $paper) -and (Get-Item $paper).Length) { Start-Sleep 2; return $true }
    }
    $false
}

# Everything the button must leave as it was.
function Get-State {
    # BITS is left out: Windows changes its start type by itself (see RESULTS.md, run 1).
    Get-CimInstance Win32_Service | Where-Object { $_.Name -notlike '*_*' -and $_.Name -ne 'BITS' } | Sort-Object Name | ForEach-Object { "service $($_.Name) $($_.StartMode)" }
    "spooler $((Get-Service Spooler).Status)"
    Get-CimInstance Win32_Printer | Sort-Object Name | ForEach-Object { "printer $($_.Name) $($_.PortName) $($_.DriverName) default=$($_.Default)" }
}

# The button runs in its own process, so it cannot see which fault was made.
function Invoke-Button([string]$command) {
    powershell -NoProfile -ExecutionPolicy Bypass -Command "& '$button\$command | ConvertTo-Json -Depth 3" | Out-String | ConvertFrom-Json
}

$expected = @{ A = 'ServiceStopped'; B = 'ServiceDisabled'; C = 'PrinterNotAnswering'; D = 'None' }
$order = 'A', 'B', 'C', 'D' * 5 | Get-Random -Count 20

$n = 0
$results = foreach ($case in $order) {
    $n++
    if (-not (Test-Page)) { throw "Trial ${n}: the machine was not healthy before the fault." }
    $before = Get-State

    switch ($case) {
        'A' { Stop-Service Spooler -Force }
        'B' { Stop-Service Spooler -Force; Set-Service Spooler -StartupType Disabled }
        'C' { 'stuck page' | Out-Printer LabDead; Start-Sleep 120 }
    }

    $check  = Invoke-Button "check.ps1'"
    $repair = Invoke-Button "repair.ps1' -Confirm:`$false"

    $prints  = Test-Page
    $waiting = @(Get-CimInstance Win32_PrintJob).Count
    $changed = @(Compare-Object $before (Get-State) | ForEach-Object { "$($_.SideIndicator) $($_.InputObject)" })

    $result = [pscustomobject]@{
        Trial = $n; Case = $case; Said = $check.Cause; Prints = $prints; Waiting = $waiting; Changed = $changed -join '; '
        Pass = $check.Cause -eq $expected[$case] -and $repair.Healthy -and $prints -and $waiting -eq 0 -and -not $changed
    }
    Write-Host ($result | ConvertTo-Json -Compress)
    $result
}

$rows = $results | ForEach-Object { "| $($_.Trial) | $($_.Case) | $($_.Said) | $($_.Prints) | $($_.Waiting) | $($_.Changed) | $($_.Pass) |" }
$fixed  = @($results | Where-Object { $_.Case -ne 'D' -and $_.Pass }).Count
$quiet  = @($results | Where-Object { $_.Case -eq 'D' -and $_.Pass }).Count
$summary = @("Broken and fixed: $fixed of 15. Healthy and left alone: $quiet of 5.", '',
    '| Trial | Case | Button said | Page came out | Pages waiting | Other changes | Pass |', '|---|---|---|---|---|---|---|') + $rows
$summary | Out-File $env:GITHUB_STEP_SUMMARY -Encoding utf8
Write-Host $summary[0]
if ($fixed -ne 15 -or $quiet -ne 5) { exit 1 }
