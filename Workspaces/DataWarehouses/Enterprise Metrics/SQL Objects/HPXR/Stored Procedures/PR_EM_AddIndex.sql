USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[PR_EM_AddIndex]    Script Date: 11/15/2012 1:24:56 PM ******/
DROP PROCEDURE [dbo].[PR_EM_AddIndex]
GO

/****** Object:  StoredProcedure [dbo].[PR_EM_AddIndex]    Script Date: 11/15/2012 1:24:56 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2012-11-15
-- Description:	Add Indexes to Enterprise Metrics Tables
-- Change Log:
-- Change Date		Change User			Change Description
-- 2013-10-07		James Hanson		Created new sproc from PR_EM_AddIndexIndex to just create the Indexs. Foreign Keys will be in a seperate sproc.
--
-- =============================================
--exec PR_EM_AddIndex
CREATE PROCEDURE [dbo].[PR_EM_AddIndex]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	--Indexes
	--dbo.EM_IndexDefinitionDim
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_IndexDefinitionDim1')
	CREATE NONCLUSTERED INDEX [Index_EM_IndexDefinitionDim1] ON [dbo].[EM_IndexDefinitionDim]
	(
		[IndexName] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_IndexDefinitionDim2')
	CREATE NONCLUSTERED INDEX [Index_EM_IndexDefinitionDim2] ON [dbo].[EM_IndexDefinitionDim]
	(
		[IndexSrcKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	--EM_MeasureDefinitionDim
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureDefinitionDim1')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureDefinitionDim1] ON [dbo].[EM_MeasureDefinitionDim]
	(
		[MeasureName] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureDefinitionDim2')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureDefinitionDim2] ON [dbo].[EM_MeasureDefinitionDim]
	(
		[MeasureDefinitionSourceTable] ASC,
		[MeasureDefinitionSourceKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	--EM_MeasureResultAttributeDim
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultAttributeDim1')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultAttributeDim1] ON [dbo].[EM_MeasureResultAttributeDim]
	(
		[AttributeName] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultAttributeDim2')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultAttributeDim2] ON [dbo].[EM_MeasureResultAttributeDim]
	(
		[AttributeValue1] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultAttributeDim3')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultAttributeDim3] ON [dbo].[EM_MeasureResultAttributeDim]
	(
		[AttributeDataSource] ASC,
		[AttributeSourceTable] ASC,
		[AttributeSourceColumn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultAttributeDim4')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultAttributeDim4] ON [dbo].[EM_MeasureResultAttributeDim]
	(
		[AttributeSourceInfoSourceKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	--EM_MeasureResultDetailFact
	
	/****** Object:  Index [Index_EM_MeasureResultDetailFact1]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact1')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact1] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultDetailKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact10]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact10')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact10] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey2] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact11]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact11')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact11] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey3] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact12]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact12')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact12] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey4] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact13]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact13')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact13] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey5] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact14]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact14')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact14] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey6] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact15]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact15')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact15] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey7] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact16]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact16')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact16] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey8] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact17]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact17')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact17] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey9] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact18]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact18')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact18] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey10] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact19]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact19')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact19] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey11] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact2]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact2')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact2] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact20]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact20')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact20] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey12] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact21]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact21')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact21] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey13] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact22]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact22')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact22] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey14] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact23]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact23')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact23] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey15] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact24]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact24')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact24] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey16] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact25]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact25')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact25] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey17] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact26]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact26')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact26] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey18] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact27]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact27')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact27] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey19] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact28]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact28')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact28] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey20] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact29]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact29')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact29] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[PeriodTimeStartKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact3]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact3')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact3] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultDetailSrcKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact30]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact30')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact30] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[PeriodTimeEndKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact31]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact31')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact31] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[PeriodDateEndKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact32]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact32')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact32] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[PeriodDateStartKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact4]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact4')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact4] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureDefinitionKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact5]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact5')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact5] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MetricDefinitionKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact6]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact6')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact6] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[IndexDefinitionKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact7]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact7')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact7] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[SpanKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact8]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact8')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact8] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey1] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	/****** Object:  Index [Index_EM_MeasureResultDetailFact9]    Script Date: 12/12/2012 11:24:03 AM ******/
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact9')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultDetailFact9] ON [dbo].[EM_MeasureResultDetailFact]
	(
		[MeasureResultAttributesKey2] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	--dbo.EM_MeasureResultFact
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact1')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact1] ON [dbo].[EM_MeasureResultFact]
	(
		[MeasureResultSrcKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact2')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact2] ON [dbo].[EM_MeasureResultFact]
	(
		[MeasureDefinitionKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact3')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact3] ON [dbo].[EM_MeasureResultFact]
	(
		[MetricDefinitionKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact4')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact4] ON [dbo].[EM_MeasureResultFact]
	(
		[IndexDefinitionKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact5')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact5] ON [dbo].[EM_MeasureResultFact]
	(
		[SpanKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact6')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact6] ON [dbo].[EM_MeasureResultFact]
	(
		[PeriodDateStartKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact7')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact7] ON [dbo].[EM_MeasureResultFact]
	(
		[PeriodTimeStartKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact8')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact8] ON [dbo].[EM_MeasureResultFact]
	(
		[PeriodTimeEndKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact9')
	CREATE NONCLUSTERED INDEX [Index_EM_MeasureResultFact9] ON [dbo].[EM_MeasureResultFact]
	(
		[PeriodDateEndKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	--Index_EM_MetricDefinitionDim1

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MetricDefinitionDim1')
	CREATE NONCLUSTERED INDEX [Index_EM_MetricDefinitionDim1] ON [dbo].[EM_MetricDefinitionDim]
	(
		[MetricDefinitionSrcKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MetricDefinitionDim2')
	CREATE NONCLUSTERED INDEX [Index_EM_MetricDefinitionDim2] ON [dbo].[EM_MetricDefinitionDim]
	(
		[MetricGoalSrcKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MetricDefinitionDim3')
	CREATE NONCLUSTERED INDEX [Index_EM_MetricDefinitionDim3] ON [dbo].[EM_MetricDefinitionDim]
	(
		[MetricName] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	
	--EM_SpanDim
	IF NOT EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_SpanDim1')
	CREATE NONCLUSTERED INDEX [Index_EM_SpanDim1] ON [dbo].[EM_SpanDim]
	(
		[SpanKey] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	

END
GO


