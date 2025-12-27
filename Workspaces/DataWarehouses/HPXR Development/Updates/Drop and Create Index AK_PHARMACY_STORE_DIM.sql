/*    ==Scripting Parameters==

    Source Server Version : SQL Server 2016 (13.0.4001)
    Source Database Engine Edition : Microsoft SQL Server Enterprise Edition
    Source Database Engine Type : Standalone SQL Server

    Target Server Version : SQL Server 2016
    Target Database Engine Edition : Microsoft SQL Server Enterprise Edition
    Target Database Engine Type : Standalone SQL Server
*/

USE [HPXR]
GO

/****** Object:  Index [AK_PHARMACY_STORE_DIM]    Script Date: 9/11/2017 4:04:22 PM ******/
DROP INDEX [AK_PHARMACY_STORE_DIM] ON [dbo].[PHARMACY_STORE_DIM]
GO

SET ANSI_PADDING ON
GO

/****** Object:  Index [AK_PHARMACY_STORE_DIM]    Script Date: 9/11/2017 4:04:22 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [AK_PHARMACY_STORE_DIM] ON [dbo].[PHARMACY_STORE_DIM]
(
	[NCPDP_ID] ASC,
	PHARMACY_NPI_ID ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 80) ON [PRIMARY]
GO


