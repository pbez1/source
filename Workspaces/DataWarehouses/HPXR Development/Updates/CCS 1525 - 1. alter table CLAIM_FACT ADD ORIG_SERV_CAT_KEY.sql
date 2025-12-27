--add new FK Field
--26:37 minutes on projectdv
use HPXR

-- Adding new field and seeding values: (added 9/28 JEP - to get rid of defaults)
Alter Table dbo.CLAIM_FACT Add ORIG_SRVC_CAT_KEY int null
GO

Update dbo.CLAIM_FACT Set ORIG_SRVC_CAT_KEY = SRVC_CAT_KEY
GO

Alter Table dbo.CLAIM_FACT Alter Column ORIG_SRVC_CAT_KEY int not null
GO

--add constraint
--1:09 minutes on projectdv
ALTER TABLE [dbo].[CLAIM_FACT] ADD CONSTRAINT [CLMLNFACT_ORIG_SRVC_CAT_KEY_FK] FOREIGN KEY([ORIG_SRVC_CAT_KEY]) REFERENCES [dbo].[SERVICE_CAT_DIM] ([SRVC_CAT_KEY])
GO

--00:00 minutes on projectdv
--check constraint
ALTER TABLE [dbo].[CLAIM_FACT] CHECK CONSTRAINT [CLMLNFACT_ORIG_SRVC_CAT_KEY_FK]
GO

-- ======================================================

-- Commented out code:

--add new field with default
--alter table CLAIM_FACT ADD ORIG_SRVC_CAT_KEY int DEFAULT 0 not null

--set default for SRVC_CAT_KEY to 0
--ALTER TABLE [dbo].[CLAIM_FACT] ADD  DEFAULT ((0)) FOR SRVC_CAT_KEY

--set ORIG KEY to current SRVC_CAT_KEY
--5:14 minutes on projectdv
--update CLAIM_FACT set ORIG_SRVC_CAT_KEY = SRVC_CAT_KEY

