use HPXR_STAGE


ALTER TABLE stage.MedicaidContractedRate
	ADD [ABABaseRate]  decimal(38,2)
		, [ABAAdmin] decimal(38,2)
		,[MCT] decimal(38,2)
GO