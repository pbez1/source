# Delete Complete Trigger Files

Import-Module '\\gruyere\is\DBA\DBAs\DBA Powershell Scripts\Modules\TidalUtils\TidalUtils.psm1'

Set-TriggerFile -TriggerFile "\\INFA\D$\Informatica\Events\CaseTrakker_Archive_Complete.txt" -DeleteFile
