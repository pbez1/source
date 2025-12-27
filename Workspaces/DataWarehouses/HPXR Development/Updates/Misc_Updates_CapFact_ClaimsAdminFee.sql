

-- Script to make the changes for the improved Claims Admin Fee Related CAP Fact data
-- ==================================================================================

-- Create Supporting Index
CREATE INDEX XIF53CLAIM_FACT ON dbo.CLAIM_FACT
(
	 CLAIM_ID ASC,
	 CLAIM_NUM ASC
)
go


-- Create new supporting stage tables

CREATE TABLE [stage].[AdminFeeParm](
	[AdminFeeScheduleID] [char](12) NOT NULL,
	[AdminFeeFundID] [char](4) NOT NULL,
	[EffectiveDate] [datetime] NOT NULL,
	[AdminFeeDesc] [char](40) NULL,
	[AdminFeePoolID] [char](12) NULL,
	[TermDate] [datetime] NULL,
	[AdminFeeRate] [money] NULL,
	[AdminFeePct] [int] NULL,
	[RetroMonths] [int] NULL,
	[PayeeProviderID] [char](12) NULL,
	[ProviderID] [char](12) NULL,
	[PaymentMethod] [char](1) NULL,
	[ProductCategory] [char](1) NULL,
	[CreatedBy] [char](20) NULL,
	[CreatedDate] [datetime] NULL,
	[ModifiedBy] [char](20) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [pkAdminFeeParm_AdminFeeScheduleID_AdminFeeFundID_EffectiveDate] PRIMARY KEY NONCLUSTERED 
(
	[AdminFeeScheduleID] ASC,
	[AdminFeeFundID] ASC,
	[EffectiveDate] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 90) 
)
GO

CREATE TABLE [stage].[ClaimAdminFeeDetail](
	[ClaimID] [char](12) NOT NULL,
	[ClaimLineNo] [int] NOT NULL,
	[SequenceNo] [smallint] NOT NULL,
	[AdminFeeScheduleID] [char](12) NULL,
	[AdminFeeFundID] [char](4) NULL,
	[AdminFeePoolID] [char](12) NULL,
	[PaymentDate] [datetime] NULL,
	[ChargeAmt] [money] NULL,
	[ConsiderChargeAmt] [money] NULL,
	[Allowed] [money] NULL,
	[PaidAmt] [money] NULL,
	[ProviderWriteOff] [money] NULL,
	[PatientResponsibility] [money] NULL,
	[PayeeProviderID] [char](12) NULL,
	[ProviderID] [char](12) NULL,
	[AdminFeeRate] [money] NULL,
	[AdminFeePct] [int] NULL,
	[CreatedBy] [char](20) NULL,
	[CreatedDate] [datetime] NULL,
	[ModifiedBy] [char](20) NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [pkClaimAdminFeeDetail_ClaimID_ClaimLineNo_SequenceNo] PRIMARY KEY NONCLUSTERED 
(
	[ClaimID] ASC,
	[ClaimLineNo] ASC,
	[SequenceNo] ASC
)WITH (PAD_INDEX  = OFF, STATISTICS_NORECOMPUTE  = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS  = ON, ALLOW_PAGE_LOCKS  = ON, FILLFACTOR = 90)
)
GO
