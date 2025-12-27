
USE HPXR
GO

-- Extra Riskpool Tables needing to be dropped
Drop Table RiskPoolRiskContract
Drop Table RiskPoolStopLossRiskPoolAssignment
Drop Table RiskPoolStopLossSet
GO

-- Regular Riskpool Tables needing to be dropped
DROP TABLE dbo.RiskPool
DROP TABLE dbo.RiskPoolServiceCategory
DROP TABLE dbo.RiskPoolPlanFactorSet
DROP TABLE dbo.RiskPoolPlanFactor
DROP TABLE dbo.RiskPoolRiskContractAssignment
DROP TABLE dbo.RiskPoolAgeSexFactor
DROP TABLE dbo.RiskPoolAgeSexFactorSet
DROP TABLE dbo.RiskPoolServiceCategoryAssignment
GO


-- Recreate Riskpool Tables in HPXR
-- ================================

CREATE TABLE [dbo].[RiskPoolServiceCategoryAssignment](
	[RiskPoolServiceCategoryAssignmentsID] [int]  NOT NULL,
	[RiskPoolID] [int] NOT NULL,
	[PCPIndicator] [char](1) NULL,
	[ServiceCategoryCode] [varchar](20) NOT NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL,
 CONSTRAINT [PK_RiskPoolServiceCategoryAssignmentsID] PRIMARY KEY CLUSTERED 
(
	[RiskPoolServiceCategoryAssignmentsID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPool](
	[RiskPoolID] [int]  NOT NULL,
	[RiskPoolCode] [varchar](20) NOT NULL,
	[RiskPoolName] [varchar](50) NULL,
	[RiskPoolType] [char](1) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_RiskPoolCode] PRIMARY KEY CLUSTERED 
(
	[RiskPoolID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolServiceCategory](
	[ServiceCategoryCode] [varchar](20) NOT NULL,
	[MajorCategoryDescription ] [varchar](35) NULL,
	[MinorCategoryDescription] [varchar](35) NULL,
	[SequenceCode] [varchar](20) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_ServiceCategoryCode] PRIMARY KEY CLUSTERED 
(
	[ServiceCategoryCode] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolPlanFactorSet](
	[PlanFactorSetID] [int]  NOT NULL,
	[PlanFactorSetCode] [varchar](20) NOT NULL,
	[PlanFactorSetName] [varchar](50) NOT NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_PlanFactorSetCode] PRIMARY KEY CLUSTERED 
(
	[PlanFactorSetID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolPlanFactor](
	[PlanFactorID] [int]  NOT NULL,
	[PlanFactorSetID] [int] NOT NULL,
	[OfficeVisit] [varchar](20) NULL,
	[HospitalVisit] [varchar](20) NULL,
	[PlanFactor] [numeric](4, 3) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_PlanFactorID ] PRIMARY KEY CLUSTERED 
(
	[PlanFactorID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolRiskContractAssignment](
	[RiskContractRiskPoolsAssignmentID] [int]  NOT NULL,
	[RiskPoolID] [int] NOT NULL,
	[BudgetAmount] [money] NULL,
	[BeginDate] [datetime] NULL,
	[EndDate] [datetime] NULL,
	[AgeSexFactorSetID] [int] NULL,
	[PlanFactorSetID] [int] NULL,
	[PRPR_ID] [int] NOT NULL,
	[SLType] [varchar](20) NULL,
	[StopLossAmount] [money] NULL,
	[PlanName] [varchar](50) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_RiskContractRiskPoolsAssignmentID ] PRIMARY KEY CLUSTERED 
(
	[RiskContractRiskPoolsAssignmentID] ASC
)
)
GO

CREATE TABLE [dbo].[RiskPoolAgeSexFactorSet](
	[AgeSexFactorSetID] [int]  NOT NULL,
	[AgeSexFactorSetCode] [varchar](20) NOT NULL,
	[AgeSexFactorSetName] [varchar](50) NULL,
	[AgeSexFactorType] [char](4) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_AgeSexFactorSetCode] PRIMARY KEY CLUSTERED 
(
	[AgeSexFactorSetID] ASC
)
)
GO

--DROP TABLE [dbo].[RiskPoolAgeSexFactor]
CREATE TABLE [dbo].[RiskPoolAgeSexFactor](
	[AgeSexFactorID] [int]  NOT NULL,
	[AgeSexFactorSetID] [int] NOT NULL,
	[BeginYearAge] [int] NULL,
	[EndYearAge] [int] NULL,
	[AgeSexFactor] [numeric](10, 3) NULL,
	[Gender] [char](1) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [varchar](20) NULL,
	[CreatedDomain] [varchar](50) NULL,
	[ModifiedDate] [datetime] NULL,
	[ModifiedBy] [varchar](20) NULL,
	[ModifiedDomain] [varchar](50) NULL,
	[ArchivedDate] [datetime] NULL,
	[ArchivedBy] [varchar](20) NULL,
	[ArchivedDomain] [varchar](50) NULL
,
 CONSTRAINT [PK_AgeSexFactorID] PRIMARY KEY CLUSTERED 
(
	[AgeSexFactorID] ASC
)
)
GO