# Fixes what check.ps1 found. Asks before every change.
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param()
$ErrorActionPreference = 'Stop'

$found = & "$PSScriptRoot\check.ps1"

switch ($found.Cause) {
    'ServiceStopped' {
        if ($PSCmdlet.ShouldProcess('Windows print service', 'Start')) { Start-Service Spooler }
    }
    'ServiceDisabled' {
        if ($PSCmdlet.ShouldProcess('Windows print service', 'Turn on and start')) {
            Set-Service Spooler -StartupType Automatic
            Start-Service Spooler
        }
    }
    'PrinterNotAnswering' {
        foreach ($page in $found.Pages) {
            if ($PSCmdlet.ShouldProcess("'$($page.DocumentName)' on $($page.PrinterName)", 'Delete the waiting page')) {
                Remove-PrintJob -PrinterName $page.PrinterName -ID $page.Id
            }
        }
        Start-Sleep 10   # Windows needs a few seconds to delete a page
    }
}

& "$PSScriptRoot\check.ps1"
