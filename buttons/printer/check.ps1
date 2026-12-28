# Finds out why printing stopped. Looks only, changes nothing.
$ErrorActionPreference = 'Stop'

$cause = 'None'
$items = @()

$service = Get-CimInstance Win32_Service -Filter "Name='Spooler'"
if ($service.State -ne 'Running') {
    $cause = if ($service.StartMode -eq 'Disabled') { 'ServiceDisabled' } else { 'ServiceStopped' }
}
else {
    # The numbers are Windows status flags. Unlike words, they are the same in every Windows language.
    $pages    = @(Get-Printer | Get-PrintJob)
    $printers = @(Get-CimInstance Win32_Printer | Where-Object Name -In $pages.PrinterName)

    if     ($items = @($printers | Where-Object { $_.PrinterState -band 1 } | ForEach-Object Name))  { $cause = 'PrinterPaused' }
    elseif ($items = @($printers | Where-Object WorkOffline | ForEach-Object Name))                  { $cause = 'PrinterSetOffline' }
    elseif ($items = @($pages | Where-Object { [int]$_.JobStatus -band 1 } | Select-Object PrinterName, Id, DocumentName)) { $cause = 'PagePaused' }
    elseif ($items = @($pages | Where-Object { [int]$_.JobStatus -band 2 } | Select-Object PrinterName, Id, DocumentName)) { $cause = 'PrinterNotAnswering' }
}

$message = @{
    None                = 'Nothing in Windows stops printing.'
    ServiceStopped      = 'The Windows print service is stopped.'
    ServiceDisabled     = 'The Windows print service is turned off. On an office computer, ask first whether it was turned off on purpose.'
    PrinterPaused       = 'The printer is paused, so pages wait.'
    PrinterSetOffline   = 'The printer is set to "Use Printer Offline", so pages wait.'
    PagePaused          = 'A page is paused and waits.'
    PrinterNotAnswering = 'The printer is not answering. Turn it on and check its cable or network: Windows then prints the waiting pages by itself.'
}[$cause]

[pscustomobject]@{ Healthy = $cause -eq 'None'; Cause = $cause; Message = $message; Items = $items }
