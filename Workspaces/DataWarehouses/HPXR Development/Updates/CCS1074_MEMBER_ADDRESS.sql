USE [HPXR]
GO

/*
 Change History:
 ------------------------------------------------------------------
 12/19/2011 Jody Pilsworth	Removed TERM_DT from PK


 ------------------------------------------------------------------
*/

/****** Object:  Table [dbo].[MEMBER_ADDRESS]    Script Date: 12/09/2011 14:09:31 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[MEMBER_ADDRESS]') AND type in (N'U'))
DROP TABLE [dbo].[MEMBER_ADDRESS]
GO

/****** Object:  Table [dbo].[MEMBER_ADDRESS]    Script Date: 12/09/2011 14:09:31 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[MEMBER_ADDRESS]') AND type in (N'U'))
BEGIN
CREATE TABLE [dbo].[MEMBER_ADDRESS](
	[MEM_KEY] [int] NOT NULL,
	[ADDR_TYPE_CD] [varchar](10) NOT NULL,
	[ADDR_TYPE_DESC] [varchar](100) NULL,
	[ADDR_LN_1] [varchar](100) NULL,
	[ADDR_LN_2] [varchar](100) NULL,
	[ADDR_LN_3] [varchar](100) NULL,
	[CITY_NAME] [varchar](100) NULL,
	[STATE_CD] [varchar](10) NULL,
	[STATE_NAME] [varchar](100) NULL,
	[ZIP_CD] [varchar](10) NULL,
	[CNTY_CD] [varchar](10) NULL,
	[CNTY_NAME] [varchar](100) NULL,
	[EFF_DT] [datetime] NOT NULL,
	[TERM_DT] [datetime] NOT NULL,
	[INS_AUDIT_KEY] [int] NOT NULL,
	[UPD_AUDIT_KEY] [int] NOT NULL,
	CONSTRAINT [MEMBER_ADDRESS_PK] PRIMARY KEY
	(
		[MEM_KEY] ASC,
		[ADDR_TYPE_CD] ASC,
		[EFF_DT] ASC
		--[TERM_DT] ASC
	)
)
END
GO

CREATE INDEX XIF1MEMBER_ADDRESS ON dbo.MEMBER_ADDRESS (MEM_KEY ASC)
GO

ALTER TABLE dbo.MEMBER_ADDRESS
	ADD CONSTRAINT MEMADDR_MEMDIM_FK FOREIGN KEY (MEM_KEY) REFERENCES MEMBER_DIM(MEM_KEY)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

SET ANSI_PADDING OFF
GO

