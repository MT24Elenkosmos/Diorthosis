# Looks at facts the printer button needs. Not a fault, not a test.
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
$ErrorActionPreference = 'Continue'
function Show([string]$when) {
    $w = Get-CimInstance Win32_Printer -Filter "Name='LabGood'"
    $g = Get-Printer LabGood -Full
    "{0,-34} Win32 state={1} status={2} ext={3} | Get-Printer status={4} hours={5}-{6} attrs={7}" -f $when, $w.PrinterState, $w.PrinterStatus, $w.ExtendedPrinterStatus, [int]$g.PrinterStatus, $g.StartTime, $g.UntilTime, $w.Attributes
    Get-PrintJob LabGood | ForEach-Object { "    page $($_.Id) status=$([int]$_.JobStatus) $($_.JobStatus) sent=$($_.SubmittedTime) hours=$($_.StartTime)-$($_.UntilTime)" }
    Get-CimInstance Win32_PrintJob | ForEach-Object { "    wmi  $($_.Name) mask=$($_.StatusMask) sent=$($_.TimeSubmitted) now=$(Get-Date)" }
}
Add-PrinterPort -Name 'C:\lab-paper.pdf'
Add-Printer -Name LabGood -DriverName 'Microsoft Print To PDF' -PortName 'C:\lab-paper.pdf'
'== spool folder'; icacls C:\Windows\System32\spool\PRINTERS; (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers').DefaultSpoolDirectory
'== registry of a printer'; Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers\LabGood' | Format-List Port, Attributes, Status, StartTime, UntilTime
'== service accounts'; Get-CimInstance Win32_Service | Where-Object Name -In Spooler, Audiosrv, AudioEndpointBuilder, W32Time | ForEach-Object { "$($_.Name) $($_.StartName) needs=$((Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\$($_.Name)").DependOnService -join ',')" }
$p = Get-CimInstance Win32_Printer -Filter "Name='LabGood'"
Show 'fresh'
$null = $p | Invoke-CimMethod -MethodName Pause; Show 'printer paused'
'a' | Out-Printer LabGood; Start-Sleep 4; Show 'printer paused, one page'
$j = Get-PrintJob LabGood | Select-Object -First 1; Suspend-PrintJob -PrinterName LabGood -ID $j.Id; Start-Sleep 2; Show 'page paused too'
"resume answered $(($p | Invoke-CimMethod -MethodName Resume).ReturnValue)"; Start-Sleep 5; Show 'printer resumed, page paused'
'b' | Out-Printer LabGood; Start-Sleep 5; Show 'second page sent'
Resume-PrintJob -PrinterName LabGood -ID $j.Id; Start-Sleep 5; Show 'page resumed'
Set-Printer LabGood -StartTime 60 -UntilTime 61; 'c' | Out-Printer LabGood; Start-Sleep 5; Show 'hours set, page sent'
Set-Printer LabGood -StartTime 0 -UntilTime 0; Start-Sleep 5; Show 'hours cleared'
Restart-Service Spooler -Force; Start-Sleep 8; Show 'service restarted'
'== checks as a person without administrator rights'
$word = ConvertTo-SecureString "Lab-$([guid]::NewGuid())" -AsPlainText -Force
$null = New-LocalUser labuser -Password $word
icacls $PWD /grant 'labuser:(OI)(CI)RX' /T /Q
foreach ($name in 'printer', 'internet', 'sound', 'clock') {
    $run = Start-Process powershell -Credential ([pscredential]::new('labuser', $word)) -WorkingDirectory C:\ -Wait -PassThru -RedirectStandardOutput "C:\Users\Public\$name.txt" -RedirectStandardError "C:\Users\Public\$name-error.txt" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"whoami; & '$PWD\buttons\$name\check.ps1' | ConvertTo-Json -Compress`""
    "$name exit=$($run.ExitCode)"; Get-Content "C:\Users\Public\$name.txt", "C:\Users\Public\$name-error.txt"
}
exit 0
