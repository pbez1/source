USE HPXR

IF OBJECT_ID('dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION
    IF OBJECT_ID('dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION >>>'
END
GO

CREATE PROCEDURE dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION
--exec PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION
AS 
BEGIN
	--truncate table HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION]
	--select * from HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION]
	
	Declare @ACTION_DT datetime
	Set @ACTION_DT = GetDate()


	--Flags record as New if prior record is Orphan
	INSERT INTO HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION]
	select 
		src.[MEME_CK]
		,src.[MEPR_PCP_TYPE]
		,case 
			when day(src.[MEPR_EFF_DT]) > 15
				then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[MEPR_EFF_DT])+1, 0)	--first day of next month
			else src.[MEPR_EFF_DT]
		end
		,case
			when day(src.[MEPR_TERM_DT] ) < 15
				then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[MEPR_TERM_DT])-1, -1)	--last day of prior month
			else src.[MEPR_TERM_DT]
		end
		,src.[GRGR_CK] 
		,src.[PRPR_ID] 
		,'NEW' as [H_ACTION_CD]
		,@ACTION_DT as [H_ACTION_DT]
	from  HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION] stage
		JOIN FACETS.dbo.CMC_MEPR_PRIM_PROV src
			on stage.[MEME_CK] = src.[MEME_CK]
			and stage.[MEPR_PCP_TYPE] = src.[MEPR_PCP_TYPE]
			and --adjusts based on 15th of month
				case 
					when day(stage.[MEPR_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[MEPR_EFF_DT])+1, 0)	--first day of next month
					else stage.[MEPR_EFF_DT]
				end
				= 
				case 
					when day(src.[MEPR_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[MEPR_EFF_DT])+1, 0)	--first day of next month
					else src.[MEPR_EFF_DT]
				end
			and --adjusts based on 15th of month
				case
					when day(stage.[MEPR_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[MEPR_TERM_DT])-1, -1)	--last day of prior month
					else stage.[MEPR_TERM_DT]
				end
				= 
				case
					when day(src.[MEPR_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[MEPR_TERM_DT])-1, -1)	--last day of prior month
					else src.[MEPR_TERM_DT]
				end
			and stage.[GRGR_CK] = src.[GRGR_CK]
			and stage.[PRPR_ID] = src.[PRPR_ID]
			--pull in only most recent record
			and stage.[H_ACTION_DT] =
			(
				select max(sub.[H_ACTION_DT])
				from HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION] sub
				where 
					sub.[MEME_CK] = stage.[MEME_CK]
					and sub.[MEPR_PCP_TYPE] = stage.[MEPR_PCP_TYPE]
					and --adjusts based on 15th of month
						case 
							when day(sub.[MEPR_EFF_DT]) > 15
								then DATEADD(MONTH, DATEDIFF(MONTH, 0, sub.[MEPR_EFF_DT])+1, 0)	--first day of next month
							else sub.[MEPR_EFF_DT]
						end
						= 
						case 
							when day(stage.[MEPR_EFF_DT]) > 15
								then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[MEPR_EFF_DT])+1, 0)	--first day of next month
							else stage.[MEPR_EFF_DT]
						end
					and --adjusts based on 15th of month
						case
							when day(sub.[MEPR_TERM_DT] ) < 15
								then DATEADD(MONTH, DATEDIFF(MONTH, -1, sub.[MEPR_TERM_DT])-1, -1)	--last day of prior month
							else sub.[MEPR_TERM_DT]
						end
						= 
						case
							when day(stage.[MEPR_TERM_DT] ) < 15
								then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[MEPR_TERM_DT])-1, -1)	--last day of prior month
							else stage.[MEPR_TERM_DT]
						end
					and stage.[GRGR_CK] = stage.[GRGR_CK]
					and stage.[PRPR_ID] = stage.[PRPR_ID]
			)
	where
		coalesce(stage.MEPR_PCP_TYPE,src.MEPR_PCP_TYPE) = 'MP'	--Medical PCP Only = 'MP'
		and 	
		stage.H_ACTION_CD = 'ORPHAN'	-- if most recent record is Orphan then add this as NEW
	
	--Flags new records (new records in source but not in destination)
	Insert Into HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION]
	select 
		src.[MEME_CK]
		,src.[MEPR_PCP_TYPE]
		,case 
			when day(src.[MEPR_EFF_DT]) > 15
				then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[MEPR_EFF_DT])+1, 0)	--first day of next month
			else src.[MEPR_EFF_DT]
		end
		,case
			when day(src.[MEPR_TERM_DT] ) < 15
				then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[MEPR_TERM_DT])-1, -1)	--last day of prior month
			else src.[MEPR_TERM_DT]
		end
		,src.[GRGR_CK] 
		,src.[PRPR_ID] 
		,'NEW' as [H_ACTION_CD]
		,@ACTION_DT as [H_ACTION_DT]
	from  FACETS.dbo.CMC_MEPR_PRIM_PROV src
		LEFT JOIN HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION] stage
			on stage.[MEME_CK] = src.[MEME_CK]
			and stage.[MEPR_PCP_TYPE] = src.[MEPR_PCP_TYPE]
			and --adjusts based on 15th of month
				case 
					when day(stage.[MEPR_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[MEPR_EFF_DT])+1, 0)	--first day of next month
					else stage.[MEPR_EFF_DT]
				end
				= 
				case 
					when day(src.[MEPR_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[MEPR_EFF_DT])+1, 0)	--first day of next month
					else src.[MEPR_EFF_DT]
				end
			and --adjusts based on 15th of month
				case
					when day(stage.[MEPR_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[MEPR_TERM_DT])-1, -1)	--last day of prior month
					else stage.[MEPR_TERM_DT]
				end
				= 
				case
					when day(src.[MEPR_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[MEPR_TERM_DT])-1, -1)	--last day of prior month
					else src.[MEPR_TERM_DT]
				end
			and stage.[GRGR_CK] = src.[GRGR_CK]
			and stage.[PRPR_ID] = src.[PRPR_ID]
	where 
		stage.MEME_CK is null	--if record doesn't exist anywhere in stage table this it's a new
		and coalesce(stage.MEPR_PCP_TYPE,src.MEPR_PCP_TYPE) = 'MP'	--Medical PCP Only = 'MP'
		

	--Flags Orphaned Records (no longer in source table)
	INSERT INTO HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION]
	select 
		stage.[MEME_CK]
		,stage.[MEPR_PCP_TYPE]
		,case 
			when day(stage.[MEPR_EFF_DT]) > 15
				then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[MEPR_EFF_DT])+1, 0)	--first day of next month
			else stage.[MEPR_EFF_DT]
		end
		,case
			when day(stage.[MEPR_TERM_DT] ) < 15
				then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[MEPR_TERM_DT])-1, -1)	--last day of prior month
			else stage.[MEPR_TERM_DT]
		end
		,stage.[GRGR_CK] 
		,stage.[PRPR_ID] 
		,'ORPHAN' as [H_ACTION_CD]
		,@ACTION_DT as [H_ACTION_DT]
	from  HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION] stage
		LEFT JOIN FACETS.dbo.CMC_MEPR_PRIM_PROV src
			on stage.[MEME_CK] = src.[MEME_CK]
			and stage.[MEPR_PCP_TYPE] = src.[MEPR_PCP_TYPE]
			and --adjusts based on 15th of month
				case 
					when day(stage.[MEPR_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[MEPR_EFF_DT])+1, 0)	--first day of next month
					else stage.[MEPR_EFF_DT]
				end
				= 
				case 
					when day(src.[MEPR_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[MEPR_EFF_DT])+1, 0)	--first day of next month
					else src.[MEPR_EFF_DT]
				end
			and --adjusts based on 15th of month
				case
					when day(stage.[MEPR_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[MEPR_TERM_DT])-1, -1)	--last day of prior month
					else stage.[MEPR_TERM_DT]
				end
				= 
				case
					when day(src.[MEPR_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[MEPR_TERM_DT])-1, -1)	--last day of prior month
					else src.[MEPR_TERM_DT]
				end
			and stage.[GRGR_CK] = src.[GRGR_CK]
			and stage.[PRPR_ID] = src.[PRPR_ID]
			--pull in most recent record (pulls in just one instead of mults)
	where 
		src.[MEME_CK] is null	--if record no longer exists in source its an orphan
		and stage.[H_ACTION_CD] <> 'ORPHAN'	--If it's already an Orphan don't reorphan again		
		and coalesce(stage.MEPR_PCP_TYPE,src.MEPR_PCP_TYPE) = 'MP'	--Medical PCP Only = 'MP'
		--find the most recent record only
		and stage.[H_ACTION_DT] =
			(
				select max(sub.[H_ACTION_DT])
				from HPXR_STAGE.stage.[CMC_MEPR_PRIM_PROV_MMF_ACTION] sub
				where 
					sub.[MEME_CK] = stage.[MEME_CK]
					and sub.[MEPR_PCP_TYPE] = stage.[MEPR_PCP_TYPE]
					and --adjusts based on 15th of month
						case 
							when day(sub.[MEPR_EFF_DT]) > 15
								then DATEADD(MONTH, DATEDIFF(MONTH, 0, sub.[MEPR_EFF_DT])+1, 0)	--first day of next month
							else sub.[MEPR_EFF_DT]
						end
						= 
						case 
							when day(stage.[MEPR_EFF_DT]) > 15
								then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[MEPR_EFF_DT])+1, 0)	--first day of next month
							else stage.[MEPR_EFF_DT]
						end
					and --adjusts based on 15th of month
						case
							when day(sub.[MEPR_TERM_DT] ) < 15
								then DATEADD(MONTH, DATEDIFF(MONTH, -1, sub.[MEPR_TERM_DT])-1, -1)	--last day of prior month
							else sub.[MEPR_TERM_DT]
						end
						= 
						case
							when day(stage.[MEPR_TERM_DT] ) < 15
								then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[MEPR_TERM_DT])-1, -1)	--last day of prior month
							else stage.[MEPR_TERM_DT]
						end
					and stage.[GRGR_CK] = stage.[GRGR_CK]
					and stage.[PRPR_ID] = stage.[PRPR_ID]
			)

END
GO
	
IF OBJECT_ID('dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_STAGE_CMC_MEPR_PRIM_PROV_MMF_ACTION >>>'
GO
