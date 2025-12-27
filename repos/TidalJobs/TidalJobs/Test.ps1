param(
    [string] $ProtectionGrp,
    [string] $AnotherVar
    )

Import-Module '\\gruyere\is\DBA\DBAs\DBA Powershell Scripts\Modules\PSPureSnap\PSPureSnap.psm1'

try{
    Write-Output $ProtectionGrp
    Write-Output $AnotherVar

    # New-PureSnap  -ProtectionGroup $ProtectionGrp 
    }
catch {
    throw "$_"
    }