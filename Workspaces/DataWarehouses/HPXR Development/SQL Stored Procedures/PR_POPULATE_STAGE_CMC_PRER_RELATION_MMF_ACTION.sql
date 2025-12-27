USE HPXR

IF OBJECT_ID('dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION') IS NOT NULL
BEGIN
    DROP PROCEDURE dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION
    IF OBJECT_ID('dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION >>>'
END
GO

CREATE PROCEDURE dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION
--exec PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION
AS 
BEGIN
	--truncate table HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION]
	--select * from HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION]
	
	Declare @ACTION_DT datetime
	Set @ACTION_DT = GetDate()

	--Find records that were prior orphans and are are now new entries
	INSERT INTO HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION]
	select 
		src.[PRPR_ID]
		,src.[PRER_PRPR_ENTITY]
		,case 
			when day(src.[PRER_EFF_DT]) > 15
				then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[PRER_EFF_DT])+1, 0)	--first day of next month
			else src.[PRER_EFF_DT]
		end
		,case
			when day(src.[PRER_TERM_DT] ) < 15
				then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[PRER_TERM_DT])-1, -1)	--last day of prior month
			else src.[PRER_TERM_DT]
		end
		,src.[PRER_PRPR_ID] 
		,'NEW' as [H_ACTION_CD]
		,@ACTION_DT as [H_ACTION_DT]
	from  HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION] stage
		JOIN FACETS.dbo.CMC_PRER_RELATION src
			on stage.[PRPR_ID] = src.[PRPR_ID]
			and stage.[PRER_PRPR_ENTITY] = src.[PRER_PRPR_ENTITY]
			and --adjusts based on 15th of month
				case 
					when day(stage.[PRER_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[PRER_EFF_DT])+1, 0)	--first day of next month
					else stage.[PRER_EFF_DT]
				end
				= 
				case 
					when day(src.[PRER_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[PRER_EFF_DT])+1, 0)	--first day of next month
					else src.[PRER_EFF_DT]
				end
			and --adjusts based on 15th of month
				case
					when day(stage.[PRER_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[PRER_TERM_DT])-1, -1)	--last day of prior month
					else stage.[PRER_TERM_DT]
				end
				= 
				case
					when day(src.[PRER_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[PRER_TERM_DT])-1, -1)	--last day of prior month
					else src.[PRER_TERM_DT]
				end
			and stage.[PRER_PRPR_ID] = src.[PRER_PRPR_ID]

			--pull in only most recent record
			and stage.[H_ACTION_DT] =
			(
				select max(sub.H_ACTION_DT)
				from HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION] sub
				where
					stage.[PRPR_ID] = sub.[PRPR_ID]
					and stage.[PRER_PRPR_ENTITY] = sub.[PRER_PRPR_ENTITY]
					and --adjusts based on 15th of month
						case 
							when day(stage.[PRER_EFF_DT]) > 15
								then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[PRER_EFF_DT])+1, 0)	--first day of next month
							else stage.[PRER_EFF_DT]
						end
						= 
						case 
							when day(sub.[PRER_EFF_DT]) > 15
								then DATEADD(MONTH, DATEDIFF(MONTH, 0, sub.[PRER_EFF_DT])+1, 0)	--first day of next month
							else sub.[PRER_EFF_DT]
						end
					and --adjusts based on 15th of month
						case
							when day(stage.[PRER_TERM_DT] ) < 15
								then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[PRER_TERM_DT])-1, -1)	--last day of prior month
							else stage.[PRER_TERM_DT]
						end
						= 
						case
							when day(sub.[PRER_TERM_DT] ) < 15
								then DATEADD(MONTH, DATEDIFF(MONTH, -1, sub.[PRER_TERM_DT])-1, -1)	--last day of prior month
							else sub.[PRER_TERM_DT]
						end
					and stage.[PRER_PRPR_ID] = sub.[PRER_PRPR_ID]
				)
		where
			coalesce(stage.[PRER_PRPR_ENTITY],src.[PRER_PRPR_ENTITY]) = 'G'	--Group Assignments Only
			and
			stage.H_ACTION_CD = 'ORPHAN'	-- if most recent record is Orphan then add this as NEW	


	--Flags new records (new records in source but not in destination)
	Insert Into HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION]
	select 
		src.[PRPR_ID]
		,src.[PRER_PRPR_ENTITY]
		,case 
			when day(src.[PRER_EFF_DT]) > 15
				then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[PRER_EFF_DT])+1, 0)	--first day of next month
			else src.[PRER_EFF_DT]
		end
		,case
			when day(src.[PRER_TERM_DT] ) < 15
				then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[PRER_TERM_DT])-1, -1)	--last day of prior month
			else src.[PRER_TERM_DT]
		end
		,src.[PRER_PRPR_ID] 
		,'NEW' as [H_ACTION_CD]
		,@ACTION_DT as [H_ACTION_DT]
	from  HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION] stage
		FULL OUTER JOIN FACETS.dbo.CMC_PRER_RELATION src
			on stage.[PRPR_ID] = src.[PRPR_ID]
			and stage.[PRER_PRPR_ENTITY] = src.[PRER_PRPR_ENTITY]
			and --adjusts based on 15th of month
				case 
					when day(stage.[PRER_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[PRER_EFF_DT])+1, 0)	--first day of next month
					else stage.[PRER_EFF_DT]
				end
				= 
				case 
					when day(src.[PRER_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[PRER_EFF_DT])+1, 0)	--first day of next month
					else src.[PRER_EFF_DT]
				end
			and --adjusts based on 15th of month
				case
					when day(stage.[PRER_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[PRER_TERM_DT])-1, -1)	--last day of prior month
					else stage.[PRER_TERM_DT]
				end
				= 
				case
					when day(src.[PRER_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[PRER_TERM_DT])-1, -1)	--last day of prior month
					else src.[PRER_TERM_DT]
				end
			and stage.[PRER_PRPR_ID] = src.[PRER_PRPR_ID]
	where 
		stage.[PRPR_ID] is null
		and coalesce(stage.[PRER_PRPR_ENTITY],src.[PRER_PRPR_ENTITY]) = 'G'	--Group Assignments Only

	--Flags Orphaned Records (no longer in source table)
	Insert Into HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION]
	select 
		stage.[PRPR_ID]
		,stage.[PRER_PRPR_ENTITY]
		,case 
			when day(stage.[PRER_EFF_DT]) > 15
				then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[PRER_EFF_DT])+1, 0)	--first day of next month
			else stage.[PRER_EFF_DT]
		end
		,case
			when day(stage.[PRER_TERM_DT] ) < 15
				then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[PRER_TERM_DT])-1, -1)	--last day of prior month
			else stage.[PRER_TERM_DT]
		end
		,stage.[PRER_PRPR_ID] 
		,'ORPHAN' as [H_ACTION_CD]
		,@ACTION_DT as [H_ACTION_DT]
	from  HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION] stage
		LEFT JOIN FACETS.dbo.CMC_PRER_RELATION src
			on stage.[PRPR_ID] = src.[PRPR_ID]
			and stage.[PRER_PRPR_ENTITY] = src.[PRER_PRPR_ENTITY]
			and --adjusts based on 15th of month
				case 
					when day(stage.[PRER_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[PRER_EFF_DT])+1, 0)	--first day of next month
					else stage.[PRER_EFF_DT]
				end
				= 
				case 
					when day(src.[PRER_EFF_DT]) > 15
						then DATEADD(MONTH, DATEDIFF(MONTH, 0, src.[PRER_EFF_DT])+1, 0)	--first day of next month
					else src.[PRER_EFF_DT]
				end
			and --adjusts based on 15th of month
				case
					when day(stage.[PRER_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[PRER_TERM_DT])-1, -1)	--last day of prior month
					else stage.[PRER_TERM_DT]
				end
				= 
				case
					when day(src.[PRER_TERM_DT] ) < 15
						then DATEADD(MONTH, DATEDIFF(MONTH, -1, src.[PRER_TERM_DT])-1, -1)	--last day of prior month
					else src.[PRER_TERM_DT]
				end
			and stage.[PRER_PRPR_ID] = src.[PRER_PRPR_ID]
	where 
		src.[PRPR_ID] is null
		and coalesce(stage.[PRER_PRPR_ENTITY],src.[PRER_PRPR_ENTITY]) = 'G'	--Group Assignments Only
		and stage.[H_ACTION_CD] <> 'ORPHAN'	--If it's already an Orphan don't reorphan again
		and stage.[H_ACTION_DT] =
		(
				select max(sub.H_ACTION_DT)
				from HPXR_STAGE.stage.[CMC_PRER_RELATION_MMF_ACTION] sub
				where
					stage.[PRPR_ID] = sub.[PRPR_ID]
					and stage.[PRER_PRPR_ENTITY] = sub.[PRER_PRPR_ENTITY]
					and --adjusts based on 15th of month
						case 
							when day(stage.[PRER_EFF_DT]) > 15
								then DATEADD(MONTH, DATEDIFF(MONTH, 0, stage.[PRER_EFF_DT])+1, 0)	--first day of next month
							else stage.[PRER_EFF_DT]
						end
						= 
						case 
							when day(sub.[PRER_EFF_DT]) > 15
								then DATEADD(MONTH, DATEDIFF(MONTH, 0, sub.[PRER_EFF_DT])+1, 0)	--first day of next month
							else sub.[PRER_EFF_DT]
						end
					and --adjusts based on 15th of month
						case
							when day(stage.[PRER_TERM_DT] ) < 15
								then DATEADD(MONTH, DATEDIFF(MONTH, -1, stage.[PRER_TERM_DT])-1, -1)	--last day of prior month
							else stage.[PRER_TERM_DT]
						end
						= 
						case
							when day(sub.[PRER_TERM_DT] ) < 15
								then DATEADD(MONTH, DATEDIFF(MONTH, -1, sub.[PRER_TERM_DT])-1, -1)	--last day of prior month
							else sub.[PRER_TERM_DT]
						end
					and stage.[PRER_PRPR_ID] = sub.[PRER_PRPR_ID]
				)
END
GO
	
IF OBJECT_ID('dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_POPULATE_STAGE_CMC_PRER_RELATION_MMF_ACTION >>>'
GO
