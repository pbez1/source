/*****************************************************************************************
Created by: Kelsang Milob
Created on: 08/31/2016
Purpose:	We consistently receive files with NON_VIABLE_REASON values with length 81.
			Increasing column sizze to 100 to handle this.
CCS: 5940
*****************************************************************************************/
ALTER TABLE stage.MATRIX_MA_LAB
ALTER COLUMN NON_VIABLE_REASON VARCHAR(100)