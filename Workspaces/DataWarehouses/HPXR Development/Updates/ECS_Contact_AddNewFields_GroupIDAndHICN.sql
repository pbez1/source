
-- Script to Update the ECS Contact database
-- Jody Pilsworth
-- Change Log:
--	10/16/2012	Created, Adding GroupID and HICN 
--

USE CustomerContact
GO

-- Adding new fields:
Alter Table dbo.ContactMember Add GroupID varchar(20) Null
GO
Alter Table dbo.ContactMember Add HICN varchar(20) Null
GO


-- Updating new fields with values from Member Dim:
Update CustomerContact.dbo.ContactMember
Set GroupID = MD.GRP_ID,
    HICN = MD.HIC_NUM
From 
	CustomerContact.dbo.ContactMember AS CM
		Inner Join HPXR.dbo.MEMBER_DIM AS MD ON CM.MemberID1 = MD.MEM_SRCKEY
GO

-- Testing:
--Select * From dbo.ContactMember Where BusinessLine = 'Medicare'

