param(
    [string] $ProtectionGrp
    )

Import-Module '\\gruyere\is\DBA\DBAs\DBA Powershell Scripts\Modules\PSPureSnap\PSPureSnap.psm1'

try{
    New-PureSnap  -ProtectionGroup $ProtectionGrp 
    }
catch {
    throw "$_"
    }

