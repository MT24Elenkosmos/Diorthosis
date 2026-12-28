# Runs a check in a new process, because Windows remembers old network settings inside a running one.
function Get-Finding([string]$check, [string]$site) {
    powershell -NoProfile -ExecutionPolicy Bypass -Command { param($file, $site) if ($site) { & $file -Site $site } else { & $file } } -args $check, $site
}
