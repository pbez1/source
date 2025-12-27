USE [CCHPReport]
GO

/****** Object:  StoredProcedure [dbo].[spEM_MedicaidCCOPaidWithin30Days]    Script Date: 3/11/2013 10:40:40 AM ******/
DROP PROCEDURE [dbo].[spEM_MedicaidCCOPaidWithin30Days]
GO

/****** Object:  StoredProcedure [dbo].[spEM_MedicaidCCOPaidWithin30Days]    Script Date: 3/11/2013 10:40:40 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		James Hanson
-- Create date: 2013-03-11
-- Description:	PHTech CCO Claims Turnaround
-- Change Log:
-- 2014-11-20	James Hanson	Adding in logic to exclude PCP Cap Payment claims
--
-- =============================================
--exec dbo.spEM_MedicaidCCOPaidWithin30Days '1/1/2013','1/31/2013'
CREATE PROCEDURE [dbo].[spEM_MedicaidCCOPaidWithin30Days]
	-- Add the parameters for the stored procedure here
	@beginPaidDate datetime
	,@endPaiDate datetime
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT  umbrella.umbrella_nm ,
			umbrella.umbrella_id ,
			acc_run_voucher_detail.claim_ud ,
			claim.received_date ,
			MIN(acc_run_voucher.check_date) AS min_paid
	INTO    #base_table
	FROM    phtechfull.dbo.accounting_run
			INNER JOIN phtechfull.dbo.acc_run_voucher ON accounting_run.accounting_run_id = acc_run_voucher.accounting_run_id
			INNER JOIN phtechfull.dbo.acc_run_voucher_detail ON acc_run_voucher.acc_run_voucher_id = acc_run_voucher_detail.acc_run_voucher_id
			INNER JOIN phtechfull.dbo.claim ON acc_run_voucher_detail.claim_id = claim.claim_id
			INNER JOIN phtechfull.dbo.eligibility ON acc_run_voucher_detail.eligibility_id = eligibility.eligibility_id
			INNER JOIN phtechfull.dbo.carrier ON eligibility.carrier_ud = carrier.carrier_ud
			INNER JOIN phtechfull.dbo.umbrella ON carrier.umbrella_id = umbrella.umbrella_id
	WHERE   acc_run_voucher_detail.service_date >= '8/1/2012'
			AND eligibility.carrier_ud LIKE 'PSCS_CCO%'
			AND umbrella.umbrella_id = 1
			and not exists	--not a PCP Cap Payment claim
			(
				select cp.claim_id
				from [PHTechFull].dbo.[claim_procedure] cp
				where 
					claim.claim_id = cp.claim_id
					and
					cp.procedurecode_ud like 'PCPPMP%'
			)
	GROUP BY umbrella.umbrella_nm ,
			umbrella.umbrella_id ,
			acc_run_voucher_detail.claim_ud ,
			claim.received_date

	---CLAIMS PROCESSING METRICS

	-----Paid within 30 days
		SELECT  
			6
			,sum(case when age < 31 then 1 else 0 end)
			,count(*)
			,@beginPaidDate
			,@endPaiDate
			,0
			,NULL
			
		FROM    
		(
			SELECT   umbrella_nm ,
							claim_ud ,
							DATEDIFF(day, received_date, min_paid) AS age ,
							CONVERT(VARCHAR(6), min_paid, 112) AS paid_month
				   FROM     #base_table
				   where min_paid between @beginPaidDate and @endPaiDate
		) foo
		GROUP BY umbrella_nm ,
				paid_month
		ORDER BY paid_month
END

GO


GRANT EXECUTE on dbo.spEM_MedicaidCCOPaidWithin30Days to PUBLIC
GO