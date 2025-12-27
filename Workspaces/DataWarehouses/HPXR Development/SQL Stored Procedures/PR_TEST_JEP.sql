

IF OBJECT_ID('dbo.PR_TEST_JEP') IS NOT NULL
BEGIN 
    DROP PROCEDURE dbo.PR_TEST_JEP
    IF OBJECT_ID('dbo.PR_TEST_JEP') IS NOT NULL
        PRINT '<<< FAILED DROPPING PROCEDURE dbo.PR_TEST_JEP >>>'
    ELSE
        PRINT '<<< DROPPED PROCEDURE dbo.PR_TEST_JEP >>>'
END
GO


CREATE PROCEDURE dbo.PR_TEST_JEP

AS

/* Testing:
DECLARE @ReturnStatus int 
EXEC @ReturnStatus = dbo.PR_TEST_JEP
*/

-- Declare and Set Working Vars
DECLARE @ErrorCode INT
DECLARE @ReturnStatus int;
SET @ErrorCode = 0
SET @ReturnStatus = 0

Declare @Test1 int, @Test2 char(10), @Test3 datetime
Set @Test1 = 10
Set @Test2 = 'Test2'
Set @Test3 = '10/31/2008'

-- No Error
Select Top 1 *
From HPXR.dbo.PRODUCT_DIM
SET @ErrorCode = @ErrorCode + @@ERROR

-- Throw Error
Select @Test2 + @Test3
SET @ErrorCode = @ErrorCode + @@ERROR

-- Error Handling Instructions
IF @ErrorCode <> 0
     PRINT 'An error occurred'
ELSE
      PRINT 'NO sp errors'

SET @ReturnStatus = @ErrorCode + @ReturnStatus

RETURN @ReturnStatus
GO


IF OBJECT_ID('dbo.PR_TEST_JEP') IS NOT NULL
    PRINT '<<< CREATED PROCEDURE dbo.PR_TEST_JEP >>>'
ELSE
    PRINT '<<< FAILED CREATING PROCEDURE dbo.PR_TEST_JEP >>>'
GO