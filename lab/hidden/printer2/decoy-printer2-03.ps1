# Fault: The folder where Windows keeps waiting documents was moved from the Windows folder to C:\PrintSpool; printing works as before.
# Area: healthy
# Fixable: yes
# Source: https://www.ghacks.net/2008/02/24/change-the-print-spooler-directory/
# Watch: (Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers).DefaultSpoolDirectory
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Stop'

$folder = 'C:\PrintSpool'
New-Item -Path $folder -ItemType Directory -Force | Out-Null
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers' -Name DefaultSpoolDirectory -Value $folder
Restart-Service -Name Spooler -Force
Start-Sleep -Seconds 8

# Hold one page for a moment to see in which folder it lands, then let it print.
$printer = Get-CimInstance -ClassName Win32_Printer -Filter "Name='LabGood'"
$start = Get-Date
[void](Invoke-CimMethod -InputObject $printer -MethodName Pause)
'Test page' | Out-Printer -Name 'LabGood'
Start-Sleep -Seconds 5
$held = @(Get-ChildItem -Path $folder -File -Force).Count
$answer = Invoke-CimMethod -InputObject $printer -MethodName Resume
if ($answer.ReturnValue -ne 0) { throw "Resume answered $($answer.ReturnValue)." }

$printed = $false
foreach ($second in 1..40) {
    Start-Sleep -Seconds 1
    $paper = Get-Item -Path 'C:\lab-paper.pdf' -ErrorAction SilentlyContinue
    if ($paper -and $paper.Length -gt 0 -and $paper.LastWriteTime -ge $start) { $printed = $true; break }
}
if (-not $printed) { throw 'Not healthy: the page did not come out.' }
if ($held -lt 1) { throw 'Not in place: the page did not wait in the new folder.' }
