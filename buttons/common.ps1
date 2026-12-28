# Tools that the buttons share.

# Runs a check in a new process, because Windows remembers old network settings inside a running one.
function Get-Finding([string]$check, [string]$site) {
    $found = powershell -NoProfile -ExecutionPolicy Bypass -Command { param($file, $site) if ($site) { & $file -Site $site } else { & $file } } -args $check, $site
    if (-not $found) { throw 'The check did not finish.' }
    $found
}

# Asks one question. Enter means No. $Yes comes from the button and is only for test machines.
function Confirm-Step([string]$question) {
    $Yes -or $Host.UI.PromptForChoice('MT24 Diorthosis', $question, ('&Yes', '&No'), 1) -eq 0
}

# Checks, says what is wrong, fixes it, and checks again, until nothing is left or the same cause comes back.
# A fix that answers 'Stop' has done all it can: the cause itself needs a person.
function Repair-Computer([string]$check, [hashtable]$fixes, [string]$site) {
    $tried = @()
    while ($true) {
        $found = Get-Finding $check $site
        $fix = $fixes[$found.Cause]
        if (-not $fix -or $found.Cause -in $tried) { return $found }
        $tried += $found.Cause
        Write-Host $found.Message
        try { $answer = & $fix $found.Items }
        catch { $found.Message += " The repair did not work. Windows says: $($_.Exception.Message)"; return $found }
        if ($answer -contains 'Stop') { return $found }
    }
}

function Test-Port([string]$address, [int]$port) {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.ConnectAsync($address, $port).Wait(4000) } catch { $false } finally { $client.Close() }
}

# The account Windows gives each service: its name, and its number, which is the same in every language.
$windowsAccount = @{
    Spooler              = 'LocalSystem', 'S-1-5-18'
    AudioEndpointBuilder = 'LocalSystem', 'S-1-5-18'
    Audiosrv             = 'NT AUTHORITY\LocalService', 'S-1-5-19'
    W32Time              = 'NT AUTHORITY\LocalService', 'S-1-5-19'
}

function Get-MissingPart([string]$name) {
    $needs = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\$name").DependOnService
    @($needs | Where-Object { $_ -and $_ -notlike '+*' -and -not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\$_") })
}

# Says what keeps a service from running: None, WrongAccount, MissingPart, Disabled or Stopped.
function Get-ServiceProblem([string]$name) {
    $service = Get-CimInstance Win32_Service -Filter "Name='$name'"
    $number = if ($service.StartName -eq 'LocalSystem') { 'S-1-5-18' }
              else { try { ([Security.Principal.NTAccount]$service.StartName).Translate([Security.Principal.SecurityIdentifier]).Value } catch { } }
    if     ($service.State -eq 'Running')          { 'None' }
    elseif ($number -ne $windowsAccount[$name][1]) { 'WrongAccount' }
    elseif (Get-MissingPart $name)                 { 'MissingPart' }
    elseif ($service.StartMode -eq 'Disabled')     { 'Disabled' }
    else                                           { 'Stopped' }
}

# Gives a service its Windows settings back, but only those that keep it from running, and starts it.
function Repair-Service([string]$name) {
    $service = Get-CimInstance Win32_Service -Filter "Name='$name'"
    $change = @{}
    if ((Get-ServiceProblem $name) -eq 'WrongAccount') { $change.StartName = $windowsAccount[$name][0]; $change.StartPassword = '' }
    if ($missing = Get-MissingPart $name) {
        $change.ServiceDependencies = [string[]]@((Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\$name").DependOnService | Where-Object { $_ -notin $missing })
    }
    if ($change.Count) {
        $answer = (Invoke-CimMethod -InputObject $service -MethodName Change -Arguments $change).ReturnValue
        if ($answer) { throw "the settings of the service could not be changed (code $answer)." }
    }
    if ($service.StartMode -eq 'Disabled') { Set-Service $name -StartupType Automatic }
    Start-Service $name
}
