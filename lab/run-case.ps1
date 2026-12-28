# One case on one throw-away machine: break, press the buttons, judge.
param([Parameter(Mandatory)][string]$Case)
$ErrorActionPreference = 'Stop'
if (-not $env:GITHUB_ACTIONS) { throw 'This script breaks Windows on purpose. It runs only on a GitHub test machine.' }

function Start-Fresh([string]$file, [string]$more) { $ErrorActionPreference = 'Continue'; powershell -NoProfile -ExecutionPolicy Bypass -Command "& '$file' $more" 2>&1 }
function Get-Judgement { (Start-Fresh "$PSScriptRoot\judge.ps1" | Out-String).Trim() -split "`n" | Select-Object -Last 1 | ConvertFrom-Json }
function Get-State { @(Start-Fresh "$PSScriptRoot\state.ps1" | ForEach-Object { "$_" } | Sort-Object -Unique) }
function Read-Tag([string]$tag) { if ((Get-Content $Case -Raw) -match "(?m)^# ${tag}: *(.+?)\s*$") { $Matches[1] } }

$buttons = "$PSScriptRoot\..\buttons"
$area = Read-Tag Area; $site = Read-Tag Site
$siteArg = if ($site) { "-Site '$site'" }

# One printer that works (it prints to a file) and one that never answers.
Add-PrinterPort -Name 'C:\lab-paper.pdf'
Add-PrinterPort -Name LabNoAnswer -PrinterHostAddress 192.0.2.1
Add-Printer -Name LabGood -DriverName 'Microsoft Print To PDF' -PortName 'C:\lab-paper.pdf'
Add-Printer -Name LabDead -DriverName 'Microsoft Print To PDF' -PortName LabNoAnswer
$hosts = [IO.File]::ReadAllBytes("$env:SystemRoot\System32\drivers\etc\hosts")

# The host of this virtual machine corrects its clock. A real computer has no such helper.
Stop-Service vmictimesync -Force -ErrorAction SilentlyContinue

$start = Get-Judgement; $stateStart = Get-State
$breakLog = Start-Fresh (Resolve-Path $Case) "; 'CASE READY'" | Out-String   # these words are missing when the case itself failed
$broken = Get-Judgement; $stateBroken = Get-State
$mark = (Get-WinEvent -LogName System -MaxEvents 1).RecordId

# Do what a person does: press, try again, and if it still fails press once more.
$presses = @(); $log = ''; $end = $broken
foreach ($press in 1, 2) {
    $said = [ordered]@{}; $after = [ordered]@{}
    foreach ($name in 'clock', 'internet', 'printer', 'sound') {
        $extra = if ($name -eq 'internet') { $siteArg }
        $out = Start-Fresh "$buttons\$name\check.ps1" "$extra | ConvertTo-Json -Depth 4 -Compress" | Out-String
        try { $said[$name] = ($out.Trim() -split "`n")[-1] | ConvertFrom-Json } catch { $said[$name] = [pscustomobject]@{ Healthy = $null; Cause = 'Crash' }; $log += $out }
    }
    foreach ($name in $said.Keys) {
        if ($said[$name].Healthy -ne $false) { continue }
        $extra = if ($name -eq 'internet') { $siteArg }
        $out = Start-Fresh "$buttons\$name\repair.ps1" "$extra -Confirm:`$false | ConvertTo-Json -Depth 4 -Compress" | Out-String
        try { $after[$name] = (($out.Trim() -split "`n")[-1] | ConvertFrom-Json).Cause } catch { $after[$name] = 'Crash'; $log += $out }
    }
    $end = Get-Judgement
    $presses += [pscustomobject]@{ Said = @($said.Keys | ForEach-Object { "${_}: $($said[$_].Cause)" }); After = @($after.Keys | ForEach-Object { "${_}: $($after[$_])" }); End = $end }
    if ($end.printer -and $end.internet -and $end.sound -and $end.clock) { break }
}
$stateEnd = Get-State

# Windows changes the start type of some services by itself. The event log says who did it (S-1-5-18 is Windows).
$byButton = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 7040 } -ErrorAction SilentlyContinue |
    Where-Object { $_.RecordId -gt $mark -and "$($_.UserId)" -ne 'S-1-5-18' } | ForEach-Object { $_.Properties[3].Value })

# Put the machine back, so that the result can leave it.
[IO.File]::WriteAllBytes("$env:SystemRoot\System32\drivers\etc\hosts", $hosts)
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
Set-ItemProperty $key -Name ProxyEnable -Value 0; Remove-ItemProperty $key -Name AutoConfigURL -ErrorAction SilentlyContinue
$ErrorActionPreference = 'Continue'
netsh advfirewall reset | Out-Null
Get-DnsClientNrptRule | Remove-DnsClientNrptRule -Force
Get-NetAdapter -Physical | ForEach-Object { Enable-NetAdapter -Name $_.Name -Confirm:$false; netsh interface ipv4 set address name="$($_.Name)" source=dhcp | Out-Null; netsh interface ipv4 set dnsservers name="$($_.Name)" source=dhcp | Out-Null }
Clear-DnsClientCache; Set-Service W32Time -StartupType Manual; Start-Service W32Time; Start-Sleep 5; w32tm /config /manualpeerlist:time.windows.com /syncfromflags:manual /update | Out-Null; w32tm /resync /force | Out-Null

# What the button changed beyond undoing the fault.
$extraChanges = @($stateEnd | Where-Object { $_ -notin $stateStart -and $_ -notin $stateBroken }) +
                @($stateStart | Where-Object { $_ -in $stateBroken -and $_ -notin $stateEnd } | ForEach-Object { "gone: $_" })
$extraChanges = @($extraChanges | Where-Object { $_ -notmatch '^(gone: )?service (\S+)' -or $Matches[2] -in $byButton })

[pscustomobject]@{
    Case = [IO.Path]::GetFileNameWithoutExtension($Case); Area = $area; Site = $site; Fault = Read-Tag Fault; Fixable = Read-Tag Fixable
    Start = $start; Broken = $broken; End = $end; Presses = $presses
    ExtraChanges = $extraChanges; BreakLog = $breakLog.Trim(); Log = $log.Trim()
} | ConvertTo-Json -Depth 5 | Out-File "result.json" -Encoding utf8
Get-Content result.json
