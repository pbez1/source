Import-Module SQLServer 
# Import-Module '\\gruyere\is\DBA\DBAs\DBA Powershell Scripts\Modules\SQLServer'

$sql = @"
    --Checking Index Stats
    DBCC SHOW_STATISTICS ("dbo.ct_pstor",[id_pstor]) WITH STAT_HEADER;   
    DBCC SHOW_STATISTICS ("dbo.ct_pstor",[ix_cc_ptype_id]) WITH STAT_HEADER;   
    DBCC SHOW_STATISTICS ("dbo.ct_pstor",[ix_ct_pstor_ptype_id_pak_value_includes]) WITH STAT_HEADER;   
    DBCC SHOW_STATISTICS ("dbo.ct_pstor",[ix_pstor_description]) WITH STAT_HEADER;   
    DBCC SHOW_STATISTICS ("dbo.ct_pstor",[ix_pstor_ptype_id_pvalue_id]) WITH STAT_HEADER;   
    DBCC SHOW_STATISTICS ("dbo.ct_pstor",[ix_pstor_pvalue_id]) WITH STAT_HEADER;   
    DBCC SHOW_STATISTICS ("dbo.ct_pstor",[ix_pstor_source_id]) WITH STAT_HEADER; 

    --Running update stats
    UPDATE STATISTICS dbo.ct_pstor id_pstor WITH SAMPLE 40 PERCENT; --WITH FULLSCAN;  
    UPDATE STATISTICS dbo.ct_pstor ix_pstor_ptype_id_pvalue_id WITH SAMPLE 40 PERCENT; --WITH FULLSCAN;  
    UPDATE STATISTICS dbo.ct_pstor ix_cc_ptype_id WITH SAMPLE 40 PERCENT; --WITH FULLSCAN;  
    UPDATE STATISTICS dbo.ct_pstor ix_ct_pstor_ptype_id_pak_value_includes WITH SAMPLE 40 PERCENT; --WITH FULLSCAN;  
    UPDATE STATISTICS dbo.ct_pstor ix_pstor_description WITH SAMPLE 40 PERCENT; --WITH FULLSCAN;  
    UPDATE STATISTICS dbo.ct_pstor ix_pstor_ptype_id_pvalue_id WITH SAMPLE 40 PERCENT; --WITH FULLSCAN;  
    UPDATE STATISTICS dbo.ct_pstor ix_pstor_pvalue_id WITH SAMPLE 40 PERCENT; --WITH FULLSCAN;  
    UPDATE STATISTICS dbo.ct_pstor ix_pstor_source_id WITH SAMPLE 40 PERCENT; --WITH FULLSCAN;  
"@

Invoke-Sqlcmd -ServerInstance 'DW' -Database 'CaseTrakker' -Query $sql
