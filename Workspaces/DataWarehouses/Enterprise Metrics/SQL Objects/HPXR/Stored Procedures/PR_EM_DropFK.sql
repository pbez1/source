USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[PR_EM_DropFK]    Script Date: 11/15/2012 1:24:56 PM ******/
DROP PROCEDURE [dbo].[PR_EM_DropFK]
GO

/****** Object:  StoredProcedure [dbo].[PR_EM_DropFK]    Script Date: 11/15/2012 1:24:56 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2012-11-15
-- Description:	Drop FKs Enterprise Metrics tables
-- Change Log:
-- Change Date		Change User			Change Description
-- 2013-10-07		James Hanson		Created new sproc from PR_EM_AddFKIndex to just drop the FKs. Indexes will be in a seperate sproc.
--
-- =============================================
--exec PR_EM_DropFK
CREATE PROCEDURE [dbo].[PR_EM_DropFK]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

--Foreign Keys
--EM_MeasureResultFact
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_EM_SPAN_DIM')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultFact] DROP CONSTRAINT [FK_EM_MeasureResultFact_EM_SPAN_DIM]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_EM_METRIC_DEFINITION_DIM')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultFact] DROP CONSTRAINT [FK_EM_MeasureResultFact_EM_METRIC_DEFINITION_DIM]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_EM_MEASURE_DEFINITION_DIM')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultFact] DROP CONSTRAINT [FK_EM_MeasureResultFact_EM_MEASURE_DEFINITION_DIM]

	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_EM_INDEX_DEFINITION_DIM')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultFact] DROP CONSTRAINT [FK_EM_MeasureResultFact_EM_INDEX_DEFINITION_DIM]

	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_DATE_PERIOD_START')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultFact] DROP CONSTRAINT [FK_EM_MeasureResultFact_DATE_PERIOD_START]

	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_DATE_PERIOD_END')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultFact] DROP CONSTRAINT [FK_EM_MeasureResultFact_DATE_PERIOD_END]

	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_TimeDim_END')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultFact] DROP CONSTRAINT [FK_EM_MeasureResultFact_TimeDim_END]

	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultFact_TimeDim_START')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultFact] DROP CONSTRAINT [FK_EM_MeasureResultFact_TimeDim_START]

--EM_MeasureResultDetailFact
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim9')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim9]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim8')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim8]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim7')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim7]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim6')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim6]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim5')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim5]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim4')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim4]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim3')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim3]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim20')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim20]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim2')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim2]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim19')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim19]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim18')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim18]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim17')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim17]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim16')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim16]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim15')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim15]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim14')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim14]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim13')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim13]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim12')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim12]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim11')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim11]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim10')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim10]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureResultAttributeDim]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_EM_MeasureDefinitionDim')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_EM_MeasureDefinitionDim]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_DATE_DIM_START')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_DATE_DIM_START]

	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailFact_DATE_DIM_END')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailFact_DATE_DIM_END]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailtFact_TimeDim_START')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailtFact_TimeDim_START]
	
	IF EXISTS 
	(	SELECT * 
		FROM sys.foreign_keys 
		WHERE object_id = OBJECT_ID(N'dbo.FK_EM_MeasureResultDetailtFact_TimeDim_END')
		AND parent_object_id = OBJECT_ID(N'dbo.EM_MeasureResultDetailFact')
	)	
	ALTER TABLE [dbo].[EM_MeasureResultDetailFact] DROP CONSTRAINT [FK_EM_MeasureResultDetailtFact_TimeDim_END]

	/*
--Indexes
	
	--EM_IndexDefinitionDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_IndexDefinitionDim1')
	DROP INDEX Index_EM_IndexDefinitionDim1 ON [dbo].EM_IndexDefinitionDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_IndexDefinitionDim2')
	DROP INDEX Index_EM_IndexDefinitionDim2 ON [dbo].EM_IndexDefinitionDim

	--EM_MeasureDefinitionDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureDefinitionDim1')
	DROP INDEX Index_EM_MeasureDefinitionDim1 ON dbo.EM_MeasureDefinitionDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureDefinitionDim2')
	DROP INDEX Index_EM_MeasureDefinitionDim2 ON dbo.EM_MeasureDefinitionDim

	--EM_MeasureResultAttributeDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultAttributeDim1')
	DROP INDEX Index_EM_MeasureResultAttributeDim1 ON dbo.EM_MeasureResultAttributeDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultAttributeDim2')
	DROP INDEX Index_EM_MeasureResultAttributeDim2 ON dbo.EM_MeasureResultAttributeDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultAttributeDim3')
	DROP INDEX Index_EM_MeasureResultAttributeDim3 ON dbo.EM_MeasureResultAttributeDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultAttributeDim4')
	DROP INDEX Index_EM_MeasureResultAttributeDim4 ON dbo.EM_MeasureResultAttributeDim



	--EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact1')
	DROP INDEX Index_EM_MeasureResultDetailFact1 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact2')
	DROP INDEX Index_EM_MeasureResultDetailFact2 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact3')
	DROP INDEX Index_EM_MeasureResultDetailFact3 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact4')
	DROP INDEX Index_EM_MeasureResultDetailFact4 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact5')
	DROP INDEX Index_EM_MeasureResultDetailFact5 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact6')
	DROP INDEX Index_EM_MeasureResultDetailFact6 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact7')
	DROP INDEX Index_EM_MeasureResultDetailFact7 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact8')
	DROP INDEX Index_EM_MeasureResultDetailFact8 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact9')
	DROP INDEX Index_EM_MeasureResultDetailFact9 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact10')
	DROP INDEX Index_EM_MeasureResultDetailFact10 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact11')
	DROP INDEX Index_EM_MeasureResultDetailFact11 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact12')
	DROP INDEX Index_EM_MeasureResultDetailFact12 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact13')
	DROP INDEX Index_EM_MeasureResultDetailFact13 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact14')
	DROP INDEX Index_EM_MeasureResultDetailFact14 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact15')
	DROP INDEX Index_EM_MeasureResultDetailFact15 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact16')
	DROP INDEX Index_EM_MeasureResultDetailFact16 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact17')
	DROP INDEX Index_EM_MeasureResultDetailFact17 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact18')
	DROP INDEX Index_EM_MeasureResultDetailFact18 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact19')
	DROP INDEX Index_EM_MeasureResultDetailFact19 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact20')
	DROP INDEX Index_EM_MeasureResultDetailFact20 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact21')
	DROP INDEX Index_EM_MeasureResultDetailFact21 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact22')
	DROP INDEX Index_EM_MeasureResultDetailFact22 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact23')
	DROP INDEX Index_EM_MeasureResultDetailFact23 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact24')
	DROP INDEX Index_EM_MeasureResultDetailFact24 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact25')
	DROP INDEX Index_EM_MeasureResultDetailFact25 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact26')
	DROP INDEX Index_EM_MeasureResultDetailFact26 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact27')
	DROP INDEX Index_EM_MeasureResultDetailFact27 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact28')
	DROP INDEX Index_EM_MeasureResultDetailFact28 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact29')
	DROP INDEX Index_EM_MeasureResultDetailFact29 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact30')
	DROP INDEX Index_EM_MeasureResultDetailFact30 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact31')
	DROP INDEX Index_EM_MeasureResultDetailFact31 ON dbo.EM_MeasureResultDetailFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultDetailFact32')
	DROP INDEX Index_EM_MeasureResultDetailFact32 ON dbo.EM_MeasureResultDetailFact


	--EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact1')
	DROP INDEX Index_EM_MeasureResultFact1 ON dbo.EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact2')
	DROP INDEX Index_EM_MeasureResultFact2 ON dbo.EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact3')
	DROP INDEX Index_EM_MeasureResultFact3 ON dbo.EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact4')
	DROP INDEX Index_EM_MeasureResultFact4 ON dbo.EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact5')
	DROP INDEX Index_EM_MeasureResultFact5 ON dbo.EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact6')
	DROP INDEX Index_EM_MeasureResultFact6 ON dbo.EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact7')
	DROP INDEX Index_EM_MeasureResultFact7 ON dbo.EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact8')
	DROP INDEX Index_EM_MeasureResultFact8 ON dbo.EM_MeasureResultFact
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MeasureResultFact9')
	DROP INDEX Index_EM_MeasureResultFact9 ON dbo.EM_MeasureResultFact


	--EM_MetricDefinitionDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MetricDefinitionDim1')
	DROP INDEX Index_EM_MetricDefinitionDim1 ON dbo.EM_MetricDefinitionDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MetricDefinitionDim2')
	DROP INDEX Index_EM_MetricDefinitionDim2 ON dbo.EM_MetricDefinitionDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_MetricDefinitionDim3')
	DROP INDEX Index_EM_MetricDefinitionDim3 ON dbo.EM_MetricDefinitionDim

	--EM_SpanDim
	IF EXISTS (SELECT name FROM sysindexes WHERE name = 'Index_EM_SpanDim1')
	DROP INDEX Index_EM_SpanDim1 ON dbo.EM_SpanDim

	*/
END

GO


