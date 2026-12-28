# Fault: The print service is turned off. Before the test, the button is answered with No, with Enter alone, and with Yes.
# Area: printer
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Set-Service Spooler -StartupType Disabled; Stop-Service Spooler -Force
foreach ($answer in 'n', '', 'y') {
    $null = $answer | powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\..\buttons\printer\repair.ps1"
    "answer '$answer' -> $((Get-Service Spooler).StartType) $((Get-Service Spooler).Status)"
}
Set-Service Spooler -StartupType Disabled; Stop-Service Spooler -Force
