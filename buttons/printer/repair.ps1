# Fixes what check.ps1 found, one cause after another. Asks before every change.
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param()
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\common.ps1"

$tried = @()
while ($true) {
    $found = Get-Finding "$PSScriptRoot\check.ps1"
    if ($found.Healthy -or $found.Cause -in $tried) { return $found }
    $tried += $found.Cause

    switch ($found.Cause) {
        'ServiceStopped' {
            if ($PSCmdlet.ShouldProcess('Windows print service', 'Start')) {
                Start-Service Spooler
                Start-Sleep 5   # the waiting pages need a few seconds to come back
            }
        }
        'ServiceDisabled' {
            if ($PSCmdlet.ShouldProcess('Windows print service', 'Turn on and start')) {
                Set-Service Spooler -StartupType Automatic
                Start-Service Spooler
                Start-Sleep 5
            }
        }
        'PrinterPaused' {
            foreach ($name in $found.Items) {
                if ($PSCmdlet.ShouldProcess($name, 'Resume printing')) {
                    Get-CimInstance Win32_Printer | Where-Object Name -EQ $name | Invoke-CimMethod -MethodName Resume | Out-Null
                }
            }
        }
        'PrinterSetOffline' {
            foreach ($name in $found.Items) {
                if ($PSCmdlet.ShouldProcess($name, 'Turn off "Use Printer Offline"')) {
                    Get-CimInstance Win32_Printer | Where-Object Name -EQ $name | Set-CimInstance -Property @{ WorkOffline = $false }
                }
            }
        }
        'PagePaused' {
            foreach ($page in $found.Items) {
                if ($PSCmdlet.ShouldProcess("'$($page.DocumentName)' on $($page.PrinterName)", 'Resume the page')) {
                    Resume-PrintJob -PrinterName $page.PrinterName -ID $page.Id
                }
            }
        }
        'PrinterNotAnswering' {
            foreach ($page in $found.Items) {
                if ($PSCmdlet.ShouldProcess("'$($page.DocumentName)' on $($page.PrinterName)", 'Delete the waiting page')) {
                    Remove-PrintJob -PrinterName $page.PrinterName -ID $page.Id
                }
            }
            Start-Sleep 10   # Windows needs a few seconds to delete a page
        }
    }
}
