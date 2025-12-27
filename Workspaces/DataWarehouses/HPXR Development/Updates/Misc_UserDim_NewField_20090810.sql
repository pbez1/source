
-- Adding USER_DIM.USER_DEPT_ID
ALTER TABLE dbo.USER_DIM 
ADD USER_DEPT_ID varchar(20) NOT NULL
CONSTRAINT UserDim_UserDept_Dflt
DEFAULT '' WITH VALUES

-- Testing:
--Select *
--From dbo.USER_DIM 
--Where USER_ID = 'e0212'

