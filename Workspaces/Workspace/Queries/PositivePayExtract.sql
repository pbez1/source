
/***********************************************************************
File: PositivePayExtract.sql
Purpose: This query gathers check information from PayDirect and formats an
output that can be used by bank automation to load and confirm checks
sent by pacificsource.

Update History
2/11/2011	Brian Pryor		Created
5/13/2011	Brian Pryor		Modified to fix new fixed width template
6/29/2011	Brian Pryor		Modified for new template. Uses zeros instead of leading spaces. Void By now in UserInfo.
9/16/2011	Brian Pryor		Modifed the Payee string logic to base string split on left instead of right side.
*************************************************************************/

DECLARE @QueryDate      datetime
SET @QueryDate = '09/15/2011'

-- Determine the day to pull data for
DECLARE @DayToGet datetime
SET @DayToGet = ISNULL(@QueryDate, DATEADD(dd, -1, CAST(CONVERT(varchar(10), GETDATE(), 101) AS datetime)));

WITH PositivePayData (AccountNum, CheckDate, CheckNum, CheckAmt, Payee, UserData, TranType, ActionInd) AS
(
	SELECT
		AM.Bank_Account_Number,										-- 'AccountNum',
		REPLACE(CONVERT(varchar(10), CR.Check_Date, 110), '-', ''),	-- 'CheckDate',
		CR.Check_Number,											-- 'CheckNum
		REPLACE(CAST(CAST(CR.Check_Amount AS MONEY) AS VARCHAR(20)), '.', ''),	-- 'CheckAmt',
		CASE WHEN CHARINDEX('Payee: ', CR.Payee) > 0 THEN
				RTRIM(REPLACE(CR.Payee, LEFT(CR.Payee, CHARINDEX('Payee: ', CR.Payee)+6), ''))
			ELSE
				RTRIM(CR.Payee)
			END,													-- 'Payee'
		CASE WHEN CHARINDEX('Payee: ', CR.Payee) > 0 THEN
				RTRIM(LEFT(REPLACE(LEFT(CR.Payee, (CHARINDEX('Payee: ', CR.Payee)-1)), 'Check voided by: ', 'Void By:'),20))
			ELSE
				''
			END,													-- 'UserData'
		CASE VoidedCheck WHEN 0 THEN 'R' ELSE 'V' END,				-- 'TranType',
		'A'															-- 'ActionInd' 
	FROM Account_Master AM WITH (NOLOCK)
		  JOIN Check_Register CR WITH (NOLOCK) ON CR.Company_Tax_ID = AM.Company_Tax_ID
		  WHERE 
		  ((CR.Check_Date = @DayToGet) 
			OR (CR.TimeStamp >= @DayToGet 
			AND CR.TimeStamp < DATEADD(dd, 1, @DayToGet) 
			AND VoidedCheck <> 0
			   )
			   )
			AND LEN(CR.Check_Number) = 9
			AND AM.Account_Type = 1
)
														-- Pos.		FieldName
SELECT													---------------------------------------------------
	REPLICATE('0', 19-LEN(AccountNum)) + AccountNum	+	-- 1-19		Account Number
	REPLICATE('0', 8-LEN(CheckDate)) + CheckDate + 		-- 20-27	CheckDate
	REPLICATE('0', 10-LEN(CheckNum)) + CheckNum	+		-- 28-37	Account Number
	REPLICATE('0', 10-LEN(CheckAmt)) + CheckAmt	+		-- 38-47	Check Amount
	Payee + REPLICATE(' ', 40-LEN(Payee)) +				-- 48-87	Payee
	UserData + REPLICATE(' ', 20-LEN(UserData)) +		-- 88-107	UserData
	TranType +											-- 108		TranType
	ActionInd AS 'FixedWidthDataString'					-- 109		ActionInd
FROM PositivePayData
ORDER BY CheckNum

-- This is a guide for spacing. To check spacing, copy/paste results from the table to just below this guide.
--              19\/    27\/	  37\/      47\/                                    87\/               107\///108,109
                   