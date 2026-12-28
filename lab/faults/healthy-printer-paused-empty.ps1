# Fault: A printer nobody uses is paused.
# Area: healthy
# Fixable: yes
if (-not $env:GITHUB_ACTIONS) { throw 'Runs only on a throw-away GitHub test machine.' }
Get-CimInstance Win32_Printer -Filter "Name='LabDead'" | Invoke-CimMethod -MethodName Pause | Out-Null
