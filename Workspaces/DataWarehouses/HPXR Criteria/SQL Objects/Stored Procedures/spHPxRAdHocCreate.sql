USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spHPxRAdHocCreate]    Script Date: 11/29/2011 17:00:09 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spHPxRAdHocCreate]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[spHPxRAdHocCreate]
GO

USE [HPXR]
GO

/****** Object:  StoredProcedure [dbo].[spHPxRAdHocCreate]    Script Date: 11/29/2011 17:00:09 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[spHPxRAdHocCreate] 
	@GroupID varchar(20) ,
	@PaidDateLo varchar(20) ,
	@PaidDateHi varchar(20) 
AS

BEGIN

declare	@DateLo datetime 
declare	@DateHi datetime

set @DateLo = @PaidDateLo 
set @DateHi = @PaidDateHi 


	declare @HPxRCriteriaCode varchar(50)
        select @HPxRCriteriaCode = 
         'AdHoc ' + cast(cast(getdate() as int) as char(5)) + ' ' +  
        isnull((select cast(cast(max(cast(substring(HPxRCriteriaCode,13,5) as int)) as int)  + 5 as varchar(4))
         from HPxRCriteria 
         where substring(HPxRCriteriaCode,1,11) = ('AdHoc ' + cast(cast(getdate() as int) as char(5)))
        ),'0')

 	declare @OldHPxRCriteriaCode varchar(50)
        select @OldHPxRCriteriaCode = 
         'AdHoc ' + cast(cast(dateadd(dd,-1,getdate()) as int) as char(5)) + ' ' + '99999' 

--         select @OldHPxRCriteriaCode
      
        DELETE FROM [HPXR].[dbo].[GroupCriteria] 
        WHERE HPxRCriteriaCode like 'AdHoc 3%' and
              HPxRCriteriaCode <= @OldHPxRCriteriaCode

        DELETE FROM [HPXR].[dbo].[HPxRCriteria] 
        WHERE HPxRCriteriaCode like 'AdHoc 3%' and
              HPxRCriteriaCode <= @OldHPxRCriteriaCode

        INSERT INTO [HPXR].[dbo].[HPxRCriteria]([HPxRCriteriaCode], [GroupSizeLowRange], [GroupSizeHighRange], [PostedDateLow], [PostedDateHigh], [IncurredDateLow], [IncurredDateHigh], [DateMigrationType], [OptionalReportTitle], [OptionalReportSubTitle], [PrintBanner], [Remarks])
        VALUES(@HPxRCriteriaCode, 0, 9999, @DateLo, @DateHi,'1/1/2000', @DateHi, ' ', ' ', ' ', ' ', ' ')

        INSERT INTO [HPXR].[dbo].[GroupCriteria]( [HPxRCriteriaCode], [GroupID], [InclusionIndicator], [Type]) --Thomas added Type here 2011-11-29
        VALUES( @HPxRCriteriaCode, @GroupID, 'Y', 'G') --Thomas added Type here 2011-11-29
       
        select @HPxRCriteriaCode AS HPxRCriteriaCode

--SELECT @DateLo AS datelo,
--	@DateHi       as datehi

END

GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[spHPxRAdHocCreate]') AND type in (N'P', N'PC'))
GRANT EXECUTE ON [dbo].[spHPxRAdHocCreate] to exec_user
GO