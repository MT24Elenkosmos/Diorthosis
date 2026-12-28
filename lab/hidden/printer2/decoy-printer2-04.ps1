# Fault: The Print Spooler is told by policy to accept no print requests from other computers, a common hardening step; printing on this computer works.
# Area: healthy
# Fixable: yes
# Source: https://www.tenable.com/audits/items/CIS_Microsoft_Windows_11_Enterprise_v3.0.0_L1.audit:18cef1b27cf91c7413d5180abd019f06
# Watch: 'remote ' + (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers').RegisterSpoolerRemoteRpcEndPoint
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

function Test-Page([string]$Name = 'LabGood') {  # a real page: does it reach the paper?
    $start = Get-Date
    try { 'Test page' | Out-Printer -Name $Name } catch { return $false }
    foreach ($second in 1..40) {
        Start-Sleep -Seconds 1
        $paper = Get-Item -Path 'C:\lab-paper.pdf' -ErrorAction SilentlyContinue
        if ($paper -and $paper.Length -gt 0 -and $paper.LastWriteTime -ge $start) { return $true }
    }
    return $false
}

$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers'
if (-not (Test-Path -Path $key)) { New-Item -Path $key -Force | Out-Null }
New-ItemProperty -Path $key -Name RegisterSpoolerRemoteRpcEndPoint -PropertyType DWord -Value 2 -Force | Out-Null
Restart-Service -Name Spooler -Force
Start-Sleep -Seconds 8

if ((Get-ItemProperty -Path $key).RegisterSpoolerRemoteRpcEndPoint -ne 2) { throw 'Not in place: the policy is missing.' }
if (-not (Test-Page)) { throw 'Not healthy: the page did not come out.' }
