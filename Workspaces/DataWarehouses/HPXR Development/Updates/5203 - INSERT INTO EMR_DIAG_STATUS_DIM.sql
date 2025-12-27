USE HPXR
GO

INSERT INTO EMR_DIAG_STATUS_DIM
select 1, 'A','Add','Y'
union
select 2, 'D','Delete','Y'
union
select 3, 'A','Add','N'
union
select 4, 'D','Delete','N'

GO

--select * from EMR_DIAG_STATUS_DIM