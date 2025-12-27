USE HPXR_STAGE

Alter Table stage.DCO_CLAIMS_PRELOAD
	ADD 
		NewClaimLineNumber int
		,NewAdjustedClaimLineNumber int
GO