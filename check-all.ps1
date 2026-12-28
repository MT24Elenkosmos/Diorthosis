# Runs the four checks and writes what they say to report.txt. Changes nothing in Windows.
$windows = Get-CimInstance Win32_OperatingSystem
$admin   = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$report  = @("MT24 Diorthosis, check only, $(Get-Date -Format s)", "$($windows.Caption) build $($windows.BuildNumber), language $((Get-UICulture).Name), formats $((Get-Culture).Name), administrator $admin", '')

foreach ($name in 'printer', 'internet', 'sound', 'clock') {
    Write-Host "Checking $name ..."
    $time = [Diagnostics.Stopwatch]::StartNew()
    try {
        $found = & "$PSScriptRoot\buttons\$name\check.ps1"
        $report += "${name}: $($found.Cause) ($([int]$time.Elapsed.TotalSeconds) s)", "  $($found.Message)", "  $($found.Items | ConvertTo-Json -Compress)", ''
    }
    catch { $report += "${name}: THE CHECK ITSELF FAILED ($([int]$time.Elapsed.TotalSeconds) s)", "  $($_.Exception.Message)", "  $($_.InvocationInfo.PositionMessage)", '' }
}
$report | Set-Content "$PSScriptRoot\report.txt" -Encoding UTF8
$report
