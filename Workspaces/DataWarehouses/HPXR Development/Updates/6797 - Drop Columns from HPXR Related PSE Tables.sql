USE HPXR

/*
jrh, removing the following columns as they have been dropped from PSE:
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
*/

ALTER TABLE [dbo].[GroupExtendedInformation]
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO

ALTER TABLE [dbo].[ContractAFA]
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO


ALTER TABLE [dbo].[Contract]
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO

ALTER TABLE [dbo].RiskPoolServiceCategoryAssignment
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO


ALTER TABLE [dbo].RiskPool
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO


ALTER TABLE [dbo].RiskPoolAgeSexFactor
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO


ALTER TABLE [dbo].RiskPoolAgeSexFactorSet
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO


ALTER TABLE [dbo].RiskPoolPlanFactor
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO



ALTER TABLE [dbo].RiskPoolPlanFactorSet
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO


ALTER TABLE [dbo].RiskPoolRiskContractAssignment
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO

ALTER TABLE [dbo].RiskPoolServiceCategory
DROP COLUMN
	CreatedDomain
	,ModifiedDomain
	,ArchivedDate
	,ArchivedBy
	,ArchivedDomain
GO