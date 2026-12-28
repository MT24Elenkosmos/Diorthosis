# One case on one throw-away machine: break, press the buttons, judge.
param([Parameter(Mandatory)][string]$Case)
$ErrorActionPreference = 'Stop'
if (-not $env:GITHUB_ACTIONS) { throw 'This script breaks Windows on purpose. It runs only on a GitHub test machine.' }
$began = [datetime]::UtcNow; $timer = [Diagnostics.Stopwatch]::StartNew()   # counts on, whatever happens to the clock

$timeouts = @(); $ranOut = '{"Healthy":null,"Cause":"Timeout"}'
Add-Type -Namespace Lab -Name Job -MemberDefinition '
[DllImport("kernel32.dll")] public static extern IntPtr CreateJobObject(IntPtr security, IntPtr name);
[DllImport("kernel32.dll")] public static extern bool AssignProcessToJobObject(IntPtr job, IntPtr process);
[DllImport("kernel32.dll")] public static extern bool TerminateJobObject(IntPtr job, uint code);'

function Write-Step([string]$step) { Write-Host "$([int]$timer.Elapsed.TotalSeconds) s: $step" }
# Runs one line in a new process. After $limit seconds, or when the job itself runs short of time, the process and its children are ended and the last line is $ranOut.
function Start-Fresh([string]$step, [int]$limit, [string]$line, [int]$lastMinute = 20) {
    Write-Step $step
    $limit = [math]::Min($limit, [math]::Max(45, $lastMinute * 60 - $timer.Elapsed.TotalSeconds))
    $file = "$env:TEMP\lab-$([guid]::NewGuid())"
    $process = Start-Process powershell "-NoProfile -ExecutionPolicy Bypass -Command `"$line`"" -NoNewWindow -PassThru -RedirectStandardOutput "$file.out" -RedirectStandardError "$file.err"
    $group = [Lab.Job]::CreateJobObject([IntPtr]::Zero, [IntPtr]::Zero); $null = [Lab.Job]::AssignProcessToJobObject($group, $process.Handle)
    $late = -not $process.WaitForExit($limit * 1000)
    if ($late) { $null = [Lab.Job]::TerminateJobObject($group, 1); $null = $process.WaitForExit(5000); $script:timeouts += "${step}: ended after $limit s"; Write-Step "${step}: out of time" }
    foreach ($end in 'err', 'out') {
        $reader = New-Object IO.StreamReader ([IO.File]::Open("$file.$end", 'Open', 'Read', 'ReadWrite')), ([Console]::OutputEncoding)
        $reader.ReadToEnd() -split '\r?\n' | Where-Object { $_.Trim() }; $reader.Close()
    }
    if ($late) { $ranOut }
}
function Get-Judgement {
    $print = Start-Fresh 'judge printer' 90 "& '$PSScriptRoot\judge.ps1' printer" | Select-Object -Last 1 | ConvertFrom-Json
    $rest = Start-Fresh 'judge internet, sound, clock' 180 "& '$PSScriptRoot\judge.ps1' internet, sound, clock" | Select-Object -Last 1 | ConvertFrom-Json
    [pscustomobject]@{ printer = [bool]$print.printer; internet = $rest.internet; sound = $rest.sound; clock = $rest.clock }   # a print test that hangs does not print
}
function Get-State { $lines = @(Start-Fresh 'state' 180 "& '$PSScriptRoot\state.ps1'"); if ($lines[-1] -ne $ranOut) { $lines | Sort-Object -Unique } }
function Read-Tag([string]$tag) { if ((Get-Content $Case -Raw) -match "(?m)^# ${tag}: *(.+?)\s*$") { $Matches[1] } }

# A case can name something more to look at (Watch) and its own way back (Undo).
function Start-Line([string]$step, [string]$line) { if ($line) { Start-Fresh $step 60 $line } }
function Test-Contact { try { $ask = [Net.WebRequest]::Create('https://github.com'); $ask.Proxy = $null; $ask.Timeout = 8000; $ask.UserAgent = 'lab'; $ask.KeepAlive = $false; $ask.GetResponse().Close(); $true } catch { [bool]$_.Exception.InnerException.Response } }

$buttons = "$PSScriptRoot\..\buttons"
$area = Read-Tag Area; $site = Read-Tag Site; $watch = Read-Tag Watch
$siteArg = if ($site) { "-Site '$site'" }

Write-Step 'set up'
# One printer that works (it prints to a file) and one that never answers.
Add-PrinterPort -Name 'C:\lab-paper.pdf'
Add-PrinterPort -Name LabNoAnswer -PrinterHostAddress 192.0.2.1
Add-Printer -Name LabGood -DriverName 'Microsoft Print To PDF' -PortName 'C:\lab-paper.pdf'
Add-Printer -Name LabDead -DriverName 'Microsoft Print To PDF' -PortName LabNoAnswer
$hosts = [IO.File]::ReadAllBytes("$env:SystemRoot\System32\drivers\etc\hosts")

# The host of this virtual machine corrects its clock. A real computer has no such helper.
Stop-Service vmictimesync -Force -ErrorAction SilentlyContinue
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\TimeProviders\VMICTimeProvider' -Name Enabled -Value 0 -ErrorAction SilentlyContinue
if ((Get-Service W32Time).Status -eq 'Running') { w32tm /config /update | Out-Null }

$start = $broken = $end = $stateStart = $stateBroken = $stateEnd = $stopped = $null; $presses = @(); $log = ''; $breakLog = ''; $watched = [ordered]@{}
try {   # whatever goes wrong in here, the machine is put back and the result is written
$start = Get-Judgement; $stateStart = Get-State; $watched.Start = Start-Line 'watch' $watch
$broke = $timer.Elapsed
$breakLog = Start-Fresh 'case' 300 "& '$(Resolve-Path $Case)'; 'CASE READY'" | Out-String   # these words are missing when the case itself failed
$broken = Get-Judgement; $stateBroken = Get-State; $watched.Broken = Start-Line 'watch' $watch
$mark = (Get-WinEvent -LogName System -MaxEvents 1).RecordId

# Do what a person does: press, try again, and if it still fails press once more.
$end = $broken
foreach ($press in 1, 2) {
    $said = [ordered]@{}; $after = [ordered]@{}; $words = @(); $round = $timer.Elapsed
    foreach ($name in 'clock', 'internet', 'printer', 'sound') {
        $extra = if ($name -eq 'internet') { $siteArg }
        $out = Start-Fresh "check $name" 300 "& '$buttons\$name\check.ps1' $extra | ConvertTo-Json -Depth 4 -Compress" 16 | Out-String; $words += "$name check: $(($out.Trim() -split "`n")[-1])"
        try { $said[$name] = ($out.Trim() -split "`n")[-1] | ConvertFrom-Json } catch { $said[$name] = [pscustomobject]@{ Healthy = $null; Cause = 'Crash' }; $log += $out }
    }
    foreach ($name in $said.Keys) {
        if ($said[$name].Healthy -ne $false) { continue }
        $extra = if ($name -eq 'internet') { $siteArg }
        $out = Start-Fresh "repair $name" 480 "& '$buttons\$name\repair.ps1' $extra -Confirm:`$false | ConvertTo-Json -Depth 4 -Compress" 16 | Out-String; $words += "$name repair: $(($out.Trim() -split "`n")[-1])"
        try { $after[$name] = (($out.Trim() -split "`n")[-1] | ConvertFrom-Json).Cause } catch { $after[$name] = 'Crash'; $log += $out }
    }
    $end = Get-Judgement
    $presses += [pscustomobject]@{ Said = @($said.Keys | ForEach-Object { "${_}: $($said[$_].Cause)" }); After = @($after.Keys | ForEach-Object { "${_}: $($after[$_])" }); End = $end; Words = $words }
    if ($end.printer -and $end.internet -and $end.sound -and $end.clock) { break }
    # The job ends after 25 minutes, and putting the machine back needs some of them.
    # GitHub gives a machine up after about ten minutes without a word from it, and then the result is lost.
    $round = $timer.Elapsed - $round
    if ($press -eq 1 -and ($timer.Elapsed + $round).TotalMinutes -gt 17) { $stopped = 'No second press: no time left in this job.'; break }
    if ($press -eq 1 -and ($timer.Elapsed - $broke + $round).TotalMinutes -gt 8.5 -and -not (Test-Contact)) { $stopped = 'No second press: this machine was cut off from GitHub for too long.'; break }
}
$stateEnd = Get-State; $watched.End = Start-Line 'watch' $watch

# Windows changes the start type of some services by itself. The event log says who did it (S-1-5-18 is Windows).
$byButton = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 7040 } -ErrorAction SilentlyContinue |
    Where-Object { $_.RecordId -gt $mark -and "$($_.UserId)" -ne 'S-1-5-18' } | ForEach-Object { $_.Properties[3].Value })
} catch { $log += "The lab itself failed: $_ $($_.InvocationInfo.PositionMessage)" }

# Put the machine back, so that the result can leave it.
$ErrorActionPreference = 'Continue'
Start-Line 'put back' (Read-Tag Undo) | Out-Null
Write-Step 'put back'
[TimeZoneInfo]::ClearCachedData(); Set-Date -Adjust ($began + $timer.Elapsed - [datetime]::UtcNow) | Out-Null
[IO.File]::WriteAllBytes("$env:SystemRoot\System32\drivers\etc\hosts", $hosts)
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
Set-ItemProperty $key -Name ProxyEnable -Value 0; Remove-ItemProperty $key -Name AutoConfigURL -ErrorAction SilentlyContinue
netsh advfirewall reset | Out-Null
Get-DnsClientNrptRule | Remove-DnsClientNrptRule -Force
Get-NetAdapter -Physical | ForEach-Object { Enable-NetAdapter -Name $_.Name -Confirm:$false; netsh interface ipv4 set address name="$($_.Name)" source=dhcp | Out-Null; netsh interface ipv4 set dnsservers name="$($_.Name)" source=dhcp | Out-Null }
Clear-DnsClientCache; Set-Service W32Time -StartupType Manual; Start-Service W32Time; Start-Sleep 5; w32tm /config /manualpeerlist:time.windows.com /syncfromflags:manual /update | Out-Null; w32tm /resync /force | Out-Null
foreach ($i in 1..12) { if ($timer.Elapsed.TotalMinutes -gt 22 -or (Test-Contact)) { break }; Start-Sleep 5 }
Write-Step 'result'

# What the button changed beyond undoing the fault, and everything that differs from the machine it found.
$extraChanges = @($stateEnd | Where-Object { $_ -notin $stateStart -and $_ -notin $stateBroken }) +
                @($stateStart | Where-Object { $_ -in $stateBroken -and $_ -notin $stateEnd } | ForEach-Object { "gone: $_" })
$sinceFault = @($stateEnd | Where-Object { $_ -notin $stateBroken }) + @($stateBroken | Where-Object { $_ -notin $stateEnd } | ForEach-Object { "gone: $_" })
if (-not ($stateStart -and $stateBroken -and $stateEnd)) { $extraChanges = $sinceFault = @() }
$extraChanges = @($extraChanges | Where-Object { $_ -notmatch '^(gone: )?service (\S+)' -or $Matches[2] -in $byButton })
$sinceFault = @($sinceFault | Where-Object { $_ -notmatch '^(gone: )?service (\S+)' -or $Matches[2] -in $byButton })

[pscustomobject]@{
    Case = [IO.Path]::GetFileNameWithoutExtension($Case); Area = $area; Site = $site; Fault = Read-Tag Fault; Fixable = Read-Tag Fixable
    Start = $start; Broken = $broken; End = $end; Presses = $presses
    ExtraChanges = $extraChanges; SinceFault = $sinceFault; Watched = $watched; Stopped = $stopped; Timeouts = $timeouts; BreakLog = $breakLog.Trim(); Log = $log.Trim()
} | ConvertTo-Json -Depth 6 | Out-File "result.json" -Encoding utf8
Get-Content result.json
exit 0   # so a red job means: no result
