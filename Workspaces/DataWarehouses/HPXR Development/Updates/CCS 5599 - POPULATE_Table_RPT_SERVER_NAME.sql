USE HPXR
GO
/************************************************************************************************
Created by: Kelsang Milob
Created on: 08/11/2016
Purpose:	Populate the table with a row with the standby server name.
			This is used in THE RPT ASO STOP LOSS SINGLE SOURCE report
			to stop the report from running when reports are pointed
			to the Standby server. The report Stored Procedure is in 
			ReportAux and is called dbo.spPopulate_RPT_ASO_STOP_LOSS_SINGLE_SOURCE.
			RPT_ASO_STOP_LOSS_SINGLE_SOURCE_... tables. The tables are queried to
			produce the Finance ASO Stoploss Single Source report.
***************************************************************************************************/
INSERT [dbo].[RPT_SERVER_NAME]
(
	[RPT_SERVER_NAME_KEY],
	[SERVER_NAME],
	[SERVER_TYPE]
)

SELECT
	D.[RPT_SERVER_NAME_KEY],
	D.[SERVER_NAME],
	D.[SERVER_TYPE]
FROM
(
	SELECT
	[RPT_SERVER_NAME_KEY] = 10,
	[SERVER_NAME] = 'SPF-SV-BISTNDBY',
	[SERVER_TYPE] = 'STANDBY'
)D
LEFT JOIN [dbo].[RPT_SERVER_NAME] S
ON D.RPT_SERVER_NAME_KEY = S.RPT_SERVER_NAME_KEY
WHERE S.RPT_SERVER_NAME_KEY IS NULL