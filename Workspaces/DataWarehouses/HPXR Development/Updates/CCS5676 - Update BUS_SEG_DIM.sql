use HPXR


/* Queries to check before and after the update script */
SELECT *
FROM HPXR.dbo.vwBUS_SEG_DIM BSD
       inner join HPXR.dbo.vwMEMBER_MONTH_FACT MMF ON BSD.BUS_SEG_KEY = MMF.BUS_SEG_KEY
WHERE BUS_SEG_1 = 'Medicare' AND BUS_SEG_2 = 'Medicaid'

select *
from BUS_SEG_DIM
where
	BUS_SEG_1 = 'Medicare' AND BUS_SEG_2 = 'Medicaid'


/* Update the business segments */

begin tran foo
UPDATE HPXR.dbo.BUS_SEG_DIM
set BUS_SEG_1 = 'Medicaid'
where
	BUS_SEG_1 = 'Medicare' AND BUS_SEG_2 = 'Medicaid'

/* Make sure the total updated is correct and then commit the transaction, rollback if any issues occur */
--commit tran foo
--rollback tran foo
