Import-Module '\\gruyere\is\DBA\DBAs\DBA Powershell Scripts\Modules\PSPureSnap\PSPureSnap.psm1'

$DestinationServer = 'sdc-dw'
$ProtectionGroup = 'DynDB1'
try {
    $PSParms = Get-PSPureParms -DestServer $DestinationServer -ProtectionGroup $ProtectionGroup 
    $PSParms
    try {
        Invoke-PSPureSnap @PSParms
        }
    catch {
        throw ("Failed to complete the 'Invoke-PSPureSnap' function: $_")
        }
    }
catch {
    throw ("Job Failed: $_")
    }
