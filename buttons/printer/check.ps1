# Finds out why printing stopped. Looks only, changes nothing.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

# Status flags of a page. Unlike words, the numbers are the same in every Windows language.
$isPaused = 1; $isPrinting = 16; $isPrinted = 128
$inTrouble = 2 + 32 + 64 + 512 + 1024   # error, offline, no paper, blocked, needs a person

$cause = 'None'
$items = @()
$note  = ''

$service = Get-ServiceProblem Spooler
if ($service -ne 'None') { $cause = "Service$service" }
else {
    # The folder where pages wait. Windows itself (S-1-5-18) must be able to write there, and in the usual folder all users (S-1-5-32-545) too.
    $folder = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers').DefaultSpoolDirectory
    $rules  = try { @((Get-Acl $folder).GetAccessRules($true, $true, [Security.Principal.SecurityIdentifier])) } catch { }   # only administrators may look
    $canWrite = @($rules | Where-Object { "$($_.AccessControlType)" -eq 'Allow' -and [int]$_.FileSystemRights -band 2 } | ForEach-Object { $_.IdentityReference.Value })
    $usual = $folder -eq "$env:SystemRoot\System32\spool\PRINTERS"
    $locked = $rules -and ($canWrite -notcontains 'S-1-5-18' -or ($usual -and -not @($canWrite | Where-Object { $_ -in 'S-1-5-32-545', 'S-1-5-11', 'S-1-1-0' })))

    $printers = @(Get-Printer)
    $pages    = @($printers | ForEach-Object { Get-PrintJob -PrinterName $_.Name -ErrorAction SilentlyContinue } | Where-Object { -not ([int]$_.JobStatus -band $isPrinted) })
    $offline  = @(Get-CimInstance Win32_Printer | Where-Object WorkOffline | ForEach-Object Name)
    $busy     = @($printers | Where-Object Name -In $pages.PrinterName | ForEach-Object { Get-Printer -Name $_.Name -Full })

    $now   = [datetime]::UtcNow.Hour * 60 + [datetime]::UtcNow.Minute   # printers count their hours in minutes of world time
    $closed = @($busy | Where-Object { $from = $_.StartTime; $to = $_.UntilTime
        if ($from -lt $to) { $now -lt $from -or $now -ge $to } elseif ($from -gt $to) { $now -ge $to -and $now -lt $from } })

    $silent = @($busy | Where-Object { $port = Get-PrinterPort -Name $_.PortName -ErrorAction SilentlyContinue
        $port.PrinterHostAddress -and -not (Test-Port $port.PrinterHostAddress $(if ($port.PortNumber) { $port.PortNumber } else { 9100 })) } | ForEach-Object Name)
    $trouble = @($pages | Where-Object { [int]$_.JobStatus -band $inTrouble -or $_.PrinterName -in $silent })

    # Pages older than a minute on a printer that is not printing anything.
    $working = @($pages | Where-Object { [int]$_.JobStatus -band $isPrinting } | ForEach-Object PrinterName)
    $old     = @(Get-CimInstance Win32_PrintJob | Where-Object { $_.TimeSubmitted -lt (Get-Date).AddMinutes(-1) } | ForEach-Object Name)
    $waiting = @($pages | Where-Object { "$($_.PrinterName), $($_.Id)" -in $old -and $_.PrinterName -notin $working })

    if     ($locked)                                                                                     { $cause = 'FolderLocked'; $items = @($folder) }
    elseif ($items = @($busy | Where-Object { [int]$_.PrinterStatus -band 1 } | ForEach-Object Name))    { $cause = 'PrinterPaused' }
    elseif ($items = @($busy | Where-Object Name -In $offline | ForEach-Object Name))                    { $cause = 'PrinterSetOffline' }
    elseif ($items = @($pages | Where-Object { [int]$_.JobStatus -band $isPaused }))                     { $cause = 'PagePaused' }
    elseif ($items = @($closed | ForEach-Object Name))                                                   { $cause = 'PrinterHours' }
    elseif ($items = @($busy | Where-Object { $_.PortName -match '^(LPT|COM)\d' -and $_.Name -in $trouble.PrinterName } | ForEach-Object Name)) { $cause = 'PrinterOldPort' }
    elseif ($items = $trouble)                                                                           { $cause = 'PrinterNotAnswering' }
    elseif ($items = $waiting)                                                                           { $cause = 'PagesWaiting' }
    elseif (-not @($printers | Where-Object PortName -NotIn 'PORTPROMPT:', 'nul:', 'SHRFAX:'))           { $cause = 'NoPrinter' }

    if ($items -and $items[0].Id) { $items = @($items | Select-Object PrinterName, Id, DocumentName) }
    $asleep = @($printers | Where-Object { [int]$_.PrinterStatus -band 1 -or $_.Name -in $offline } | ForEach-Object Name)
    if ($cause -eq 'None' -and $asleep) { $note = " Note: '$($asleep -join "', '")' is paused or set offline. If that is the printer you need, print a page and press the button again." }
}

$message = @{
    None                = 'Windows sees nothing that stops printing. If the paper still does not come, check the printer itself.'
    ServiceStopped      = 'The Windows print service is stopped.'
    ServiceDisabled     = 'The Windows print service is turned off. On an office computer, ask first whether it was turned off on purpose.'
    ServiceWrongAccount = 'The Windows print service cannot start, because it is set to use a wrong account.'
    ServiceMissingPart  = 'The Windows print service cannot start, because it waits for a program that is no longer there.'
    FolderLocked        = 'Windows may not write in the folder where pages wait for the printer.'
    PrinterPaused       = 'The printer is paused, so pages wait.'
    PrinterSetOffline   = 'The printer is set to "Use Printer Offline", or it was off or unplugged. Check first that it is on and connected.'
    PagePaused          = 'A page is paused and waits.'
    PrinterHours        = 'The printer is set to work only at certain hours, and this is not one of them.'
    PrinterOldPort      = 'The printer is set to an old kind of plug (LPT or COM) and does not answer there. Open its properties, tab Ports, and choose its USB or network port.'
    PrinterNotAnswering = 'The printer is not answering. Turn it on, check paper, cable or network: Windows then prints the waiting pages by itself.'
    PagesWaiting        = 'Pages wait, and Windows does not say why. Turn the printer off and on. If they still wait, delete them and print again.'
    NoPrinter           = 'No printer is installed on this computer.'
}[$cause] + $note

[pscustomobject]@{ Healthy = $cause -eq 'None'; Cause = $cause; Message = $message; Items = $items }
