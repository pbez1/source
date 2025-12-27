USE [admin]
GO

/****** Object:  UserDefinedFunction [dbo].[fnSplit]    Script Date: 5/22/2014 10:14:54 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fnSplit]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [dbo].[fnSplit]
GO

/****** Object:  UserDefinedFunction [dbo].[fnSplit]    Script Date: 5/22/2014 10:14:54 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fnSplit]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
BEGIN
execute dbo.sp_executesql @statement = N'

CREATE FUNCTION [dbo].[fnSplit](
    @sInputList VARCHAR(8000) -- List of delimited items
  , @sDelimiter VARCHAR(50) = '','' -- delimiter that separates items
) RETURNS @List TABLE (id int,item VARCHAR(8000))

BEGIN
DECLARE @sItem VARCHAR(8000), @index int
SET @index=1

WHILE CHARINDEX(@sDelimiter,@sInputList,0) <> 0
BEGIN

SELECT
  @sItem=RTRIM(LTRIM(SUBSTRING(@sInputList,1,CHARINDEX(@sDelimiter,@sInputList,0)-1))),
  @sInputList=RTRIM(LTRIM(SUBSTRING(@sInputList,CHARINDEX(@sDelimiter,@sInputList,0)+LEN(@sDelimiter),LEN(@sInputList))))

IF LEN(@sItem) > 0
  INSERT INTO @List SELECT @index,@sItem
  SET @index=@index + 1
END

IF LEN(@sInputList) > 0
INSERT INTO @List SELECT @index,@sInputList -- Put the last item in


RETURN
END



' 
END

GO

