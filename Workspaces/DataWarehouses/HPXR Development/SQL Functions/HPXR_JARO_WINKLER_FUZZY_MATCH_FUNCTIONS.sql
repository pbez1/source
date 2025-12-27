
-- *************************************************************** 
-- Functions for Jaro Fuzzy Matching
-- Created (borrowed really):  Jody Pilsworth // 2/8/2012
--
-- The Jaro-Winkler distance (Winkler, 1999) is a measure of similarity between two strings. 
-- It is a variant ofthe Jaro distance metric (Jaro, 1989, 1995) and mainly used in the area
-- of record linkage (duplicate detection). The higher the Jaro-Winkler distance for two 
-- strings is, the more similar the strings are. The Jaro-Winkler distance metric is designed 
-- and best suited for short strings such as person names. The score is normalized such 
-- that 0 equates to no similarity and 1 is an exact match.
--
-- Function List:
--		1. fnGetCommonCharacters (Used in calculating the Jaro Winkler Match Score)
--		2. fncalculateMatchWindow (Used in calculating the Jaro Winkler Match Score)
--		3. fncalculateTranspositions (Used in calculating the Jaro Winkler Match Score)
--		4. fncalculateJaro (Used in calculating the Jaro Winkler Match Score)
--		5. fncalculatePrefixLength (Used in calculating the Jaro Winkler Match Score)
--		6. fncalculateJaroWinkler (Primary Function to calculate the Jaro Winkler Match Score)
--		7. fnStrClean (Cleans a string of certain characters)
--
--	Notes:
--		* Does not work well with PO Box% addresses as they get a high score for obvious differences
-- 
-- Modifications:
-- Date			Version		Name			Description
-- ---------------------------------------------------------------------
-- 02/08/2012		1.0		Jody Pilsworth	Initial creation
--
--
-- *************************************************************** 

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fnGetCommonCharacters]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fnGetCommonCharacters]
GO
CREATE FUNCTION [dbo].fnGetCommonCharacters(@firstWord VARCHAR(MAX), @secondWord VARCHAR(MAX), @matchWindow INT)RETURNS VARCHAR(MAX) 
AS
BEGIN	
	DECLARE @CommonChars VARCHAR(MAX)	
	DECLARE @copy VARCHAR(MAX)	
	DECLARE @char CHAR(1)	
	DECLARE @foundIT BIT	
	DECLARE @f1_len INT	
	DECLARE @f2_len INT	
	DECLARE @i INT	
	DECLARE @j INT	
	DECLARE @j_Max INT	
	SET	@CommonChars = ''    
	IF @firstWord IS NOT NULL AND @secondWord IS NOT NULL     
	BEGIN		
	SET @f1_len = LEN(@firstWord)		
	SET @f2_len = LEN(@secondWord)		
	SET @copy = @secondWord		
	SET @i = 1		
	WHILE @i < (@f1_len + 1)		
	BEGIN			
	SET	@char = SUBSTRING(@firstWord, @i, 1)			
	SET @foundIT = 0			
	-- Set J starting value			
	IF @i - @matchWindow > 1			
	BEGIN				
	SET @j = @i - @matchWindow			
	END			
	ELSE			
	BEGIN				
	SET @j = 1			
	END
	-- Set J stopping value			
	IF @i + @matchWindow <= @f2_len			
	BEGIN				
	SET @j_Max = @i + @matchWindow			
	END			
	ELSE			
	IF @f2_len < @i + @matchWindow			
	BEGIN				
	SET @j_Max = @f2_len			
	END			
	WHILE @j < (@j_Max + 1) AND @foundIT = 0			
	BEGIN				
	IF SUBSTRING(@copy, @j, 1) = @char				
	BEGIN					
	SET	@foundIT = 1					
	SET	@CommonChars = @CommonChars + @char					
	SET @copy = STUFF(@copy, @j, 1, '#')				
	END				
	SET @j = @j + 1			
	END				
	SET @i = @i + 1		
	END    
	END	
	RETURN @CommonChars
END
GO


IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fncalculateMatchWindow]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fncalculateMatchWindow]
GO
CREATE FUNCTION [dbo].[fncalculateMatchWindow](@s1_len INT, @s2_len INT) RETURNS INT 
AS 
BEGIN	
DECLARE @matchWindow INT
SET	@matchWindow =	
	CASE	
		WHEN @s1_len >= @s2_len	THEN (@s1_len / 2) - 1
		ELSE (@s2_len / 2) - 1
	END	
RETURN @matchWindow
END
GO


IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fncalculateTranspositions]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fncalculateTranspositions]
GO
CREATE FUNCTION [dbo].[fncalculateTranspositions](@s1_len INT, @str1 VARCHAR(MAX), @str2 VARCHAR(MAX)) RETURNS INT 
AS 
BEGIN	
DECLARE @transpositions INT	
DECLARE @i INT	
SET	@transpositions = 0	
SET	@i = 0	
WHILE @i < @s1_len	
BEGIN		
IF SUBSTRING(@str1, @i+1, 1) <> SUBSTRING(@str2, @i+1, 1)		
BEGIN			
SET	@transpositions = @transpositions + 1		
END		
SET @i = @i + 1	
END	
SET	@transpositions = @transpositions / 2	
RETURN @transpositions
END
GO


-- ****************** Functions for Jaro **********************************************************************

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fncalculateJaro]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fncalculateJaro]
GO
CREATE FUNCTION [dbo].[fncalculateJaro](@str1 VARCHAR(MAX), @str2 VARCHAR(MAX)) RETURNS FLOAT 
AS 
BEGIN	DECLARE	@Common1				VARCHAR(MAX)	
DECLARE	@Common2				VARCHAR(MAX)	
DECLARE @Common1_Len			INT	
DECLARE	@Common2_Len			INT	
DECLARE @s1_len					INT  	
DECLARE @s2_len					INT 	
DECLARE	@transpose_cnt			INT	
DECLARE @match_window			INT	
DECLARE @jaro_distance			FLOAT
SET		@transpose_cnt			= 0	
SET		@match_window			= 0	
SET		@jaro_distance			= 0
Set @s1_len = LEN(@str1)	
Set @s2_len = LEN(@str2)
SET	@match_window = dbo.fncalculateMatchWindow(@s1_len, @s2_len)	
SET	@Common1 = dbo.fnGetCommonCharacters(@str1, @str2, @match_window)	
SET @Common1_Len = LEN(@Common1)	
IF @Common1_Len = 0 OR @Common1 IS NULL	
BEGIN		
RETURN 0			
END
SET @Common2 = dbo.fnGetCommonCharacters(@str2, @str1, @match_window)	
SET @Common2_Len = LEN(@Common2)	
IF @Common1_Len <> @Common2_Len OR @Common2 IS NULL	
BEGIN		
RETURN 0	
END	
SET	@transpose_cnt = dbo.[fncalculateTranspositions](@Common1_Len, @Common1, @Common2)
SET	@jaro_distance = @Common1_Len / (3.0 * @s1_len) + @Common1_Len / (3.0 * @s2_len) + (@Common1_Len - @transpose_cnt) / (3.0 * @Common1_Len)	
RETURN @jaro_distance
END
GO

-- ****************** Functions for Jaro-Winkler ***************************************************************
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fncalculatePrefixLength]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fncalculatePrefixLength]
GO
CREATE FUNCTION [dbo].[fncalculatePrefixLength](@firstWord VARCHAR(MAX), @secondWord VARCHAR(MAX))RETURNS INT 
As 
BEGIN	
DECLARE @f1_len INT	
DECLARE @f2_len INT    
DECLARE	@minPrefixTestLength INT	
DECLARE @i INT	
DECLARE @n INT	
DECLARE @foundIT BIT	
SET	@minPrefixTestLength = 4    
IF @firstWord IS NOT NULL AND @secondWord IS NOT NULL     
BEGIN		
SET @f1_len = LEN(@firstWord)		
SET @f2_len = LEN(@secondWord)		
SET @i = 0		
SET	@foundIT = 0		
SET @n = CASE
			WHEN @minPrefixTestLength < @f1_len AND @minPrefixTestLength < @f2_len THEN @minPrefixTestLength
			WHEN @f1_len < @f2_len AND @f1_len < @minPrefixTestLength THEN @f1_len
			ELSE @f2_len					
		 END
WHILE @i < @n AND @foundIT = 0		
BEGIN			
IF SUBSTRING(@firstWord, @i+1, 1) <> SUBSTRING(@secondWord, @i+1, 1)			
BEGIN				
SET @minPrefixTestLength = @i				
SET @foundIT = 1			
END			
SET @i = @i + 1		
END	
END    
RETURN @minPrefixTestLength
END
GO


IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fncalculateJaroWinkler]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fncalculateJaroWinkler]
GO
CREATE FUNCTION [dbo].[fncalculateJaroWinkler](@str1 VARCHAR(MAX), @str2 VARCHAR(MAX)) RETURNS float 
AS 
BEGIN	
DECLARE @jaro_distance			FLOAT	
DECLARE @jaro_winkler_distance	FLOAT	
DECLARE @prefixLength			INT	
DECLARE @prefixScaleFactor		FLOAT	
SET		@prefixScaleFactor	= 0.1 --Constant = .1	
SET		@jaro_distance	= dbo.fncalculateJaro(@str1, @str2)		
SET		@prefixLength	= dbo.fncalculatePrefixLength(@str1, @str2)	
SET		@jaro_winkler_distance = @jaro_distance + ((@prefixLength * @prefixScaleFactor) * (1.0 - @jaro_distance))	
RETURN	@jaro_winkler_distance
END
GO
-- ****************** Functions for Jaro-Winkler ***************************************************************


-- ****************** Miscellaneous Functions *****************************************************************
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fnStrClean]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fnStrClean]
GO
CREATE Function [dbo].[fnStrClean](@p_str1 VARCHAR(MAX)) RETURNS VARCHAR(MAX) 
AS 
BEGIN  
DECLARE @ret_value VARCHAR(MAX) 
SET @ret_value = @p_str1 
SET @ret_value = REPLACE(@ret_value, '.', '') 
SET @ret_value = REPLACE(@ret_value, ',', '')  
SET @ret_value = REPLACE(@ret_value, '-', '')  
SET @ret_value = REPLACE(@ret_value, ';', '')  
SET @ret_value = REPLACE(@ret_value, ':', '')   
RETURN @ret_value
END
GO
-- ****************** Miscellaneous Functions *****************************************************************


-- Example Query:

--SELECT 
--	NameLookup.name_group_id
--	, NameInput.Cust_Id
--	, NameInput.Name_Input
--	, NameLookup.first_name 
--	, NameLookup.first_name_normalized
--	, NameInput.Last_Name
--	, dbo.fnJaroWinkler(NameInput.Name_Input
--	, NameLookup.first_name) AS Jaro3
--	,  RANK() OVER  (Partition BY NameLookup.name_group_id ORDER BY dbo.JaroWinkler(NameInput.Name_Input,  NameLookup.first_name) Desc) Jar02 
--FROM 
--	NameInput 
--		CROSS JOIN NameLookup 
--Where dbo.JaroWinkler(NameInput.Name_Input, NameLookup.first_name) > .95
--Order by NameLookup.name_group_id
