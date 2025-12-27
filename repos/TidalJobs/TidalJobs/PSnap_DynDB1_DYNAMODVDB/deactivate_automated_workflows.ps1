invoke-sqlcmd -ServerInstance "DYNAMODVDB" -Database "admin" -Query "EXEC admin.dbo.spCaseTrakkerDevPostRefresh" -Querytimeout 0 -AbortOnError
