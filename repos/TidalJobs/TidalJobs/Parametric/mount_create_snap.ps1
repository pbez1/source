param (
    $DestinationServer,
    $ProtectionGrp
    )

Import-Module '\\gruyere\is\DBA\DBAs\DBA Powershell Scripts\Modules\PSPureSnap\PSPureSnap.psm1'

if (!$DestinationServer -or $DestinationServer -eq '' -or !$ProtectionGrp -or $ProtectionGrp -eq '') {
    Throw 'Missing parameters.  You must supply a -DestinationServer AND a -ProtectionGrp parameter when executing this file.'
    }

try {
    $PSParms = Get-PSPureParms -DestServer $DestinationServer -ProtectionGroup $ProtectionGrp 
    $PSParms
    try {
        Invoke-PSPureSnap @PSParms -CreateNewSnap
        }
    catch {
        throw ("Failed to complete the 'Invoke-PSPureSnap' function: $_")
        }
    }
catch {
    throw ("Job Failed: $_")
    }
