# Fixes what check.ps1 found, one cause after another. Asks before every change.
#Requires -RunAsAdministrator
param([switch]$Yes)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

$startService = { if (Confirm-Step 'Give the Windows print service its normal settings and start it?') { Repair-Service Spooler } }
$deletePages = {
    param($pages)
    foreach ($page in $pages) {
        if (Confirm-Step "Delete the waiting page '$($page.DocumentName)' on '$($page.PrinterName)'?") { Remove-PrintJob -PrinterName $page.PrinterName -ID $page.Id }
    }
    Start-Sleep 10   # Windows needs a few seconds to delete a page
}

Repair-Computer "$PSScriptRoot\check.ps1" @{
    ServiceStopped      = $startService
    ServiceDisabled     = $startService
    ServiceWrongAccount = $startService
    ServiceMissingPart  = $startService
    FolderLocked        = {
        param($folder)
        if (Confirm-Step "Give Windows and the users of this computer the usual rights on '$folder'?") {
            # The rights that a new Windows gives: Windows, administrators, users.
            icacls "$folder" /grant '*S-1-5-18:(OI)(CI)(R,W,D,WDAC,WO,DC)' '*S-1-5-32-544:(OI)(CI)(R,W,D,WDAC,WO,DC)' '*S-1-5-32-545:(CI)(S,WD,AD,REA,RA)' | Out-Null
        }
    }
    PrinterPaused       = {
        param($names)
        foreach ($name in $names) {
            if (Confirm-Step "Resume printing on '$name'?") { Get-CimInstance Win32_Printer | Where-Object Name -EQ $name | Invoke-CimMethod -MethodName Resume | Out-Null }
        }
    }
    PrinterSetOffline   = {
        param($names)
        foreach ($name in $names) {
            if (Confirm-Step "Turn off 'Use Printer Offline' on '$name'?") { Get-CimInstance Win32_Printer | Where-Object Name -EQ $name | Set-CimInstance -Property @{ WorkOffline = $false } }
        }
    }
    PagePaused          = {
        param($pages)
        foreach ($page in $pages) {
            if (Confirm-Step "Print the paused page '$($page.DocumentName)' on '$($page.PrinterName)'?") { Resume-PrintJob -PrinterName $page.PrinterName -ID $page.Id }
        }
        Start-Sleep 5
    }
    PrinterHours        = {
        param($names)
        foreach ($name in $names) {
            if (Confirm-Step "Let '$name' print at any hour?") { Set-Printer -Name $name -StartTime 0 -UntilTime 0 }
        }
    }
    PagesWaiting        = $deletePages
    PrinterNotAnswering = { param($pages) & $deletePages $pages; 'Stop' }
}
