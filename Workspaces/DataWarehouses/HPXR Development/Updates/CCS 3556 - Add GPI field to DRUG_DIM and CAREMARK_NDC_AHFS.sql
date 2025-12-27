use HPXR
GO

--add GPI field to DRUG_DIM
ALTER TABLE [dbo].[DRUG_DIM]
	ADD GPI varchar(14) null
GO

--add GPI field to CAREMARK_NDC_AHFS
ALTER TABLE stage.CAREMARK_NDC_AHFS
	ADD GPI varchar(14) null
GO
/* review query

select GPI,count(*)
from [dbo].[DRUG_DIM]
group by GPI
order by GPI

NULL			403249
				1
00000000000000	2

select 
	GPI,COUNT(*)
from RXCLAIMLINE_FACT rf
	join DRUG_DIM d
		on rf.DRUG_KEY = d.DRUG_KEY
where left(RXFILLEDDATEKEY,4) = 2014
Group by GPI
order by GPI
	
NULL			32462
				11
00000000000000	9

select GenericProductID
from FACETS.dbo.aaCaremarkRxClaimDetail
group by GenericProductID

*/