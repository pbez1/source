
use HPXR

--Update historical Rx data (that isn't being reloaded to show a negative AWP amount on reversals
update rf
set AWP_AMT = abs(AWP_AMT)*-1
from RXCLAIMLINE_FACT rf
	join RXCLAIMLINE_DIM rd
		on rf.RXCLAIMLINE_KEY = rd.RXCLAIMLINE_KEY
where
	rd.REVERSAL_IND = 'Y'
	and
	AWP_AMT > 0