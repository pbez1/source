USE HPXR_STAGE
GO


ALTER TABLE stage.OrphanedRxClaims
	ADD ReversalExists bit
		,DeniedInd bit
go