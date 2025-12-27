use HPXR
GO

DELETE from UM_USER_DIM
where UM_USER_KEY = 0
GO


INSERT INTO UM_USER_DIM
select
	0
	,'Unknown'
	,'Unknown'
	,0
	,0
UNION
select
	-1
	,'batch_user'
	,'batch_user'
	,0
	,0
GO
