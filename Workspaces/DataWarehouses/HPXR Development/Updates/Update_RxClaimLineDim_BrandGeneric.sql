
-- Reset X to OTC
Update [dbo].[RXCLAIMLINE_DIM]
Set BRAND_GENERIC = 'Over the Counter'
Where BRAND_GENERIC = 'X'
GO

-- Reset B to Brand
Update [dbo].[RXCLAIMLINE_DIM]
Set BRAND_GENERIC = 'Brand'
Where BRAND_GENERIC = 'B'
GO

-- Reset G to Generic
Update [dbo].[RXCLAIMLINE_DIM]
Set BRAND_GENERIC = 'Generic'
Where BRAND_GENERIC = 'G'
GO

-- Reset U to Undetermined
Update [dbo].[RXCLAIMLINE_DIM]
Set BRAND_GENERIC = 'Undetermined'
Where BRAND_GENERIC = 'U'
GO

-- Validating Updates
Select BRAND_GENERIC,Count(*)
From [dbo].[RXCLAIMLINE_DIM]
Group By BRAND_GENERIC
Order By BRAND_GENERIC


--===========================================

-- Testing

--Select *
--From [dbo].[DRUG_DIM]

--Select *
--From [dbo].[RXCLAIMLINE_DIM]


--Select DATA_SOURCE_CD, GENERIC_CD, GENERIC_DESC
--From [dbo].[RXCLAIMLINE_DIM]
--Group By DATA_SOURCE_CD, GENERIC_CD, GENERIC_DESC
--Order By GENERIC_CD, GENERIC_DESC, DATA_SOURCE_CD

--Select BRAND_GENERIC,Count(*)
--From [dbo].[RXCLAIMLINE_DIM]
--Group By BRAND_GENERIC
--Order By BRAND_GENERIC

--Select RF.*
--From [dbo].[RXCLAIMLINE_FACT] As RF Inner Join [dbo].[RXCLAIMLINE_DIM] AS RD ON RF.[RXCLAIMLINE_KEY] = RD.[RXCLAIMLINE_KEY]
--Where BRAND_GENERIC = 'X'

--Select *
--From [dbo].[DRUG_DIM]
--Where BRAND_GENERIC = 'X'




/*

IIF
( 
DrugType = '1' 
OR DrugType = '5' 
,'B' 
,IIF
( 
DrugType = '2' 
OR DrugType = '3' 
,'G' 
,IIF
( 
DrugType = '4' 
,'X' 
,'U'
)
)
)

IIF 
( 
RTRIM(DrugType) = '2' 
OR RTRIM(DrugType) = '3'
,'Generic'
,IIF
(
RTRIM(DrugType) = '1' 
OR RTRIM(DrugType) = '5'
,'Brand'
,'Undetermined'
)
) 

*/

/*

-- New Logic!! 10/27/2013

IIF
( 
DrugType = '1' 
OR DrugType = '5' 
,'Brand' 
,IIF
( 
DrugType = '2' 
OR DrugType = '3' 
,'Generic' 
,IIF
( 
DrugType = '4' 
,'Over the Counter (OTC)' 
,'Undetermined'
)
)
)


*/
