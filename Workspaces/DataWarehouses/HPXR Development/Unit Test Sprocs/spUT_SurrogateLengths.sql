use HPXR 


--exec spUT_SurrogateLengths

drop procedure if exists dbo.spUT_SurrogateLengths
go

create procedure [dbo].[spUT_SurrogateLengths]

as 
begin


-- =============================================
-- Author:		Matt Adams
-- Create date: 4/7/2020
-- Description:	Collects surrogate key values of HPXR for unit testing
-- Change Log
-- Date			User			Description of Change
-- 2020-04-07	Matt Adams		Initial Creation
-- 2020-04-30   Matt Adams      Updated to exclude CLAIM_SEQ_NUM
-- =============================================


    declare @RunDatetime datetime = GETDATE()

    update sl 
    set Active = 'N'
    from AUX_DATA.bi.UT_SurrogateLengths sl
    where DatetimeAdded <> @RunDatetime and Active <> 'N'


    insert into AUX_DATA.bi.UT_SurrogateLengths
    select col.TABLE_CATALOG, col.TABLE_SCHEMA, col.TABLE_NAME, col.COLUMN_NAME, null, null, null, @RunDatetime, 'Y'
    from  INFORMATION_SCHEMA.KEY_COLUMN_USAGE iskey with (nolock)
    join INFORMATION_SCHEMA.COLUMNS col with (nolock)
        on iskey.TABLE_NAME = col.TABLE_NAME
        and iskey.COLUMN_NAME = col.COLUMN_NAME
        and iskey.TABLE_SCHEMA = col.TABLE_SCHEMA
    where 
        col.DATA_TYPE = 'int' 
        and 
        OBJECTPROPERTY(OBJECT_ID(iskey.CONSTRAINT_SCHEMA + '.' + QUOTENAME(iskey.CONSTRAINT_NAME)), 'IsPrimaryKey') = 1



    declare @ColCount bigint = (SELECT max(Id) FROM AUX_DATA.bi.UT_SurrogateLengths where Active = 'Y') 
    declare @ColName varchar(255) 
    declare @TabName varchar(255)
    declare @TabSchema varchar(255)
    declare @Db varchar(255)
    declare @LoopCount bigint = (SELECT min(Id) FROM AUX_DATA.bi.UT_SurrogateLengths where Active = 'Y') 
    declare @SQLCommand nvarchar(max)
    
    while (@ColCount>=@LoopCount)
    begin
        select @ColName = ColName, @TabName = TabName, @TabSchema = TabSchema, @Db = Db FROM AUX_DATA.bi.UT_SurrogateLengths where Id = @LoopCount and DatetimeAdded = @RunDatetime

        set @SQLCommand = '
            declare @MaximumValue bigint = (select max('+ @ColName +') from '+ @Db +'.'+ @TabSchema +'.'+ @TabName +' with (nolock))
            declare @MinimumValue bigint = (select min('+ @ColName +') from '+ @Db +'.'+ @TabSchema +'.'+ @TabName +' with (nolock))
            declare @MaxIntSize bigint = 2147483647            

            update AUX_DATA.bi.UT_SurrogateLengths                  
            set 
                MaximumValue = @MaximumValue
                , MinimumValue = @MinimumValue
                , PercentUsed = (cast(@MaximumValue as float) * 100 / cast(@MaxIntSize as float))
            where 
                Id = '+ convert(nvarchar(max),@LoopCount) +' 
        '
    
    exec sp_executesql @SQLCommand                   
    --print @SQLCommand
    --print @LoopCount 
    
    set @LoopCount = @LoopCount + 1                    
    end  


    select count(*)
    from AUX_DATA.bi.UT_SurrogateLengths
    where PercentUsed > 90 and Active = 'Y'
    and ColName <> 'CLAIM_SEQ_NUM'  -- the source of this is controlled by Facets: 
                                    -- select max(BLCL_SEQ_NO) from FACETS.dbo.CMC_BLCL_CLM_DTL

/*
    select *
    from AUX_DATA.bi.UT_SurrogateLengths
    where Active = 'Y'
    order by PercentUsed desc
*/

end 
