# Finds out why printing stopped. Looks only, changes nothing.
$ErrorActionPreference = 'Stop'

$cause = 'None'
$pages = @()

$service = Get-CimInstance Win32_Service -Filter "Name='Spooler'"
if ($service.State -ne 'Running') {
    $cause = if ($service.StartMode -eq 'Disabled') { 'ServiceDisabled' } else { 'ServiceStopped' }
}
else {
    # 2 is the "error" flag of a print job. The number is the same in every Windows language.
    $pages = @(Get-Printer | Get-PrintJob | Where-Object { [int]$_.JobStatus -band 2 } |
        Select-Object PrinterName, Id, DocumentName)
    if ($pages) { $cause = 'PrinterNotAnswering' }
}

$message = @{
    None                = 'Printing is fine on this computer.'
    ServiceStopped      = 'The Windows print service is stopped.'
    ServiceDisabled     = 'The Windows print service is turned off. On an office computer, ask first whether it was turned off on purpose.'
    PrinterNotAnswering = 'The printer is not answering. Turn it on and check its cable or network: Windows then prints the waiting pages by itself.'
}[$cause]

[pscustomobject]@{ Healthy = $cause -eq 'None'; Cause = $cause; Message = $message; Pages = $pages }
