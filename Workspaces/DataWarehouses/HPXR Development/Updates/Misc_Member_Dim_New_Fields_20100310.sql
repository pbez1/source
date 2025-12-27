
-- Adding New Subscriber phone field in MEMBER_DIM
-- sourced from SBAD.SBAD_PHONE and SBAD.SBAD_PHONE_EXT
Alter Table HPXR.dbo.MEMBER_DIM
Add PHONE varchar(20) NULL, PHONE_EXT varchar(4) NULL
GO
