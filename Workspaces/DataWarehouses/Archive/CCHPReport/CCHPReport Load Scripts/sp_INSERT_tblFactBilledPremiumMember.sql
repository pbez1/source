USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactBilledPremiumMember]    Script Date: 11/11/2010 15:04:59 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_INSERT_tblFactBilledPremiumMember]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[sp_INSERT_tblFactBilledPremiumMember]
GO

USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[sp_INSERT_tblFactBilledPremiumMember]    Script Date: 11/11/2010 15:04:59 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[sp_INSERT_tblFactBilledPremiumMember]
--execute [sp_INSERT_tblFactBilledPremiumMember]
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    
    	--fill fact table
	TRUNCATE TABLE tblFactBilledPremiumMember
	--select * from tblFactBilledPremiumMember
	INSERT INTO tblFactBilledPremiumMember
	select
		tblFactBilledPremiumMemberSTAGING.[txtPremiumNumber]
		,tblFactBilledPremiumMemberSTAGING.[sysDimGroupID]
		,tblFactBilledPremiumMemberSTAGING.[sysDimMemberID]
		,tblFactBilledPremiumMemberSTAGING.[sysDimMemberCoverageID]
		,tblFactBilledPremiumMemberSTAGING.[sysDimBenefitPlanID]
		,tblFactBilledPremiumMemberSTAGING.[sysFactMemberMonthId]
		,convert(varchar,tblFactBilledPremiumMemberSTAGING.[sysDimCalendarIDBill],112) as [sysDimCalendarIDBill]
		,convert(varchar,tblFactBilledPremiumMemberSTAGING.[sysDimCalendarIDPremium],112) as [sysDimCalendarIDPremium]
		,tblFactBilledPremiumMemberSTAGING.sysDimPremiumTypeID
		,tblFactBilledPremiumMemberSTAGING.[numMemberPremiumAmount]
		,tblFactBilledPremiumMemberSTAGING.[numGovernmentPremiumAmount]
		,tblFactBilledPremiumMemberSTAGING.[numPremiumAmount]
		,tblFactBilledPremiumMemberSTAGING.[flgValidated]
		,tblFactBilledPremiumMemberSTAGING.[sysDimSourceID]
	from mephitic.DBO.tblFactBilledPremiumMemberSTAGING
	
	--addforeign keys on tblFactBilledPremiumMember

	ALTER TABLE [dbo].[tblFactBilledPremiumMember]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimBenefitPlan] FOREIGN KEY([sysDimBenefitPlanID])
	REFERENCES [dbo].[tblDimBenefitPlan] ([sysId])
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember] CHECK CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimBenefitPlan]
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimCalendar] FOREIGN KEY([sysDimCalendarIDBill])
	REFERENCES [dbo].[tblDimCalendar] ([sysId])
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember] CHECK CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimCalendar]
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimCalendar1] FOREIGN KEY([sysDimCalendarIDPremium])
	REFERENCES [dbo].[tblDimCalendar] ([sysId])
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember] CHECK CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimCalendar1]
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimGroup] FOREIGN KEY([sysDimGroupID])
	REFERENCES [dbo].[tblDimGroup] ([sysId])
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember] CHECK CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimGroup]
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimMember] FOREIGN KEY([sysDimMemberID])
	REFERENCES [dbo].[tblDimMember] ([sysId])
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember] CHECK CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimMember]


	ALTER TABLE [dbo].[tblFactBilledPremiumMember]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimMemberCoverage] FOREIGN KEY([sysDimMemberCoverageID])
	REFERENCES [dbo].[tblDimMemberCoverage] ([sysId])
	

	ALTER TABLE [dbo].[tblFactBilledPremiumMember] CHECK CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimMemberCoverage]
	
	ALTER TABLE [dbo].[tblFactBilledPremiumMember]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimSource] FOREIGN KEY([sysDimSourceID])
	REFERENCES [dbo].[tblDimSource] ([sysId])


	ALTER TABLE [dbo].[tblFactBilledPremiumMember] CHECK CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimSource]

	ALTER TABLE [dbo].[tblFactBilledPremiumMember]  WITH CHECK ADD  CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimPremiumType] FOREIGN KEY([sysDimPremiumTypeID])
	REFERENCES [dbo].[tblDimPremiumType] ([sysId])


	ALTER TABLE [dbo].[tblFactBilledPremiumMember] CHECK CONSTRAINT [FK_tblFactBilledPremiumMember_tblDimPremiumType]
	
	--indexes
	--/****** Object:  Index [PK_tblFactBilledPremiumMember]    Script Date: 11/10/2010 13:19:50 ******/
	--IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'PK_tblFactBilledPremiumMember')
	--DROP INDEX [PK_tblFactBilledPremiumMember] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )
	

	--/****** Object:  Index [PK_tblFactBilledPremiumMember]    Script Date: 11/10/2010 13:19:50 ******/
	--CREATE UNIQUE NONCLUSTERED INDEX [PK_tblFactBilledPremiumMember] ON [dbo].[tblFactBilledPremiumMember] 
	--(
	--	[sysId] ASC
	--)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
	


	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimBenefitPlanID]    Script Date: 11/10/2010 13:18:21 ******/
	IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'AI_tblFactBilledPremiumMember_DimBenefitPlanID')
	DROP INDEX [AI_tblFactBilledPremiumMember_DimBenefitPlanID] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )
	

	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimBenefitPlanID]    Script Date: 11/10/2010 13:18:21 ******/
	CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumMember_DimBenefitPlanID] ON [dbo].[tblFactBilledPremiumMember] 
	(
		[sysDimBenefitPlanID] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
	

	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimCalendarIDBill]    Script Date: 11/10/2010 13:18:47 ******/
	IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'AI_tblFactBilledPremiumMember_DimCalendarIDBill')
	DROP INDEX [AI_tblFactBilledPremiumMember_DimCalendarIDBill] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )
	


	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimCalendarIDBill]    Script Date: 11/10/2010 13:18:48 ******/
	CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumMember_DimCalendarIDBill] ON [dbo].[tblFactBilledPremiumMember] 
	(
		[sysDimCalendarIDBill] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
	

	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimCalendarIDPremium]    Script Date: 11/10/2010 13:18:58 ******/
	IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'AI_tblFactBilledPremiumMember_DimCalendarIDPremium')
	DROP INDEX [AI_tblFactBilledPremiumMember_DimCalendarIDPremium] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )
	


	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimCalendarIDPremium]    Script Date: 11/10/2010 13:18:58 ******/
	CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumMember_DimCalendarIDPremium] ON [dbo].[tblFactBilledPremiumMember] 
	(
		[sysDimCalendarIDPremium] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
	

	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimGroupID]    Script Date: 11/10/2010 13:19:08 ******/
	IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'AI_tblFactBilledPremiumMember_DimGroupID')
	DROP INDEX [AI_tblFactBilledPremiumMember_DimGroupID] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )
	

	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimGroupID]    Script Date: 11/10/2010 13:19:08 ******/
	CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumMember_DimGroupID] ON [dbo].[tblFactBilledPremiumMember] 
	(
		[sysDimGroupID] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
	

	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimMemberCoverageID]    Script Date: 11/10/2010 13:19:19 ******/
	IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'AI_tblFactBilledPremiumMember_DimMemberCoverageID')
	DROP INDEX [AI_tblFactBilledPremiumMember_DimMemberCoverageID] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )
	


	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimMemberCoverageID]    Script Date: 11/10/2010 13:19:19 ******/
	CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumMember_DimMemberCoverageID] ON [dbo].[tblFactBilledPremiumMember] 
	(
		[sysDimMemberCoverageID] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
	

	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimMemberID]    Script Date: 11/10/2010 13:19:30 ******/
	IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'AI_tblFactBilledPremiumMember_DimMemberID')
	DROP INDEX [AI_tblFactBilledPremiumMember_DimMemberID] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )
	


	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimMemberID]    Script Date: 11/10/2010 13:19:31 ******/
	CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumMember_DimMemberID] ON [dbo].[tblFactBilledPremiumMember] 
	(
		[sysDimMemberID] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
	

	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimSourceID]    Script Date: 11/10/2010 13:19:41 ******/
	IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'AI_tblFactBilledPremiumMember_DimSourceID')
	DROP INDEX [AI_tblFactBilledPremiumMember_DimSourceID] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )
	


	/****** Object:  Index [AI_tblFactBilledPremiumMember_DimSourceID]    Script Date: 11/10/2010 13:19:41 ******/
	CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumMember_DimSourceID] ON [dbo].[tblFactBilledPremiumMember] 
	(
		[sysDimSourceID] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]
	
	
	--20110309 (jrh): new index
	/****** Object:  Index [AI_tblFactBilledPremiumMember_PremiumNumber]    Script Date: 03/09/2011 15:35:23 ******/
	IF  EXISTS (SELECT * FROM sys.indexes WHERE object_id = OBJECT_ID(N'[dbo].[tblFactBilledPremiumMember]') AND name = N'AI_tblFactBilledPremiumMember_PremiumNumber')
	DROP INDEX [AI_tblFactBilledPremiumMember_PremiumNumber] ON [dbo].[tblFactBilledPremiumMember] WITH ( ONLINE = OFF )

	/****** Object:  Index [AI_tblFactBilledPremiumMember_PremiumNumber]    Script Date: 03/09/2011 15:35:24 ******/
	CREATE NONCLUSTERED INDEX [AI_tblFactBilledPremiumMember_PremiumNumber] ON [dbo].[tblFactBilledPremiumMember] 
	(
		[txtPremiumNumber] ASC
	)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON) ON [PRIMARY]


END

GO


