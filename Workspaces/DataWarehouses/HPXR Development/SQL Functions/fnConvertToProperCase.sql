
/****** Object:  UserDefinedFunction [dbo].[fnConvertToProperCase]    Script Date: 02/18/2012 12:53:39 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fnConvertToProperCase]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fnConvertToProperCase]
GO


/****** Object:  UserDefinedFunction [dbo].[fnConvertToProperCase]    Script Date: 02/18/2012 12:50:29 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


Create Function  [dbo].[fnConvertToProperCase] 
                    (@Value          varchar(100)) 
                     Returns         varchar(100)

/**************************************************************************************************
*
* Procedure............... fnConvertToProperCase
* Purpose................. Convert text from UPPER CASE to Proper Case (Mixed Case)
* Parameters.............. @Value          -- Text to be converted to Proper Case
* Returns................. @ProperCaseText -- Output value that has been converted to Proper Case
* Dependencies............ none
* Tables.................. none  
* Procedures Called....... none
*                         
*
*************************************************************************************************** 
*  Revision History  
*************************************************************************************************** 
*  Version  Date     Developer         Description
*  -------  -------- ----------------  ------------------------------------------------------------
*  1.00.00  01.05.09 Aaron Gray        Initial version
*  1.01.00  06.24.09 Bryan Goodwin	   Converted to function
*  1.02.00  03.08.11 Bryan Goodwin     Add address abbrev. PMB to always be uppercase
*  1.02.00  02.18.12 Jody Pilsworth	   Copied (stole really) from Facets db for CustomerContact
***************************************************************************************************/

BEGIN
  DECLARE @Word           varchar(100)  -- Temp variable for each word
  DECLARE @c              char(1)       -- Storage for each character
  DECLARE @i              int           -- counter
  DECLARE @IsWhiteSpace   as bit        -- Flag to indicate a white space
  Declare @ProperCaseText varchar(100)  -- Return value

  SET @ProperCaseText = ''
  SET @Word           = ''
  SET @i              = 1
  SET @IsWhiteSpace   = 1
  SET @Value          = LOWER(@Value)  --Convert every character to lower Case



  -- Loop while the counter is less than the length of the text

  WHILE (@i <= len(@Value) + 1)
  BEGIN --Begin while
    SET @c = SUBSTRING(@Value,@i,1)         -- Get the current character in the word
    IF @IsWhiteSpace = 1 SET @c = UPPER(@c)   
    SET @IsWhiteSpace = case 
                          when (ASCII(@c) between 48 and 58)  then 0
                          when (ASCII(@c) between 64 and 90)  then 0
                          when (ASCII(@c) between 96 and 123) then 0
                          else 1
                        end --end case
    IF @IsWhiteSpace = 0
      BEGIN
        SET @Word = @Word + @c                -- Append character to @Word if it is not a whitespace
      END
    ELSE
      BEGIN
        --Deal with any exceptions
        SET @Word = CASE
                WHEN SUBSTRING(@Word,1,2) = 'Mc'  AND LEN(@Word) > 2 THEN STUFF(@Word, 3, 1, UPPER(SUBSTRING(@Word, 3, 1)))
                WHEN @Word = 'Pmb' THEN 'PMB'
                WHEN @Word = 'Nw'  THEN 'NW'
                WHEN @Word = 'Sw'  THEN 'SW'
                WHEN @Word = 'Ne'  THEN 'NE'
                WHEN @Word = 'Se'  THEN 'SE'
                WHEN @Word = 'Po'  THEN 'PO'
              ELSE @Word
              END 
        SET @ProperCaseText = @ProperCaseText + @Word + @c
        SET @Word = ''                          -- Reset @Word for next word
      END
      SET @i = @i + 1                           -- Increment the counter
  END -- end while

  Return @ProperCaseText
END
GO


