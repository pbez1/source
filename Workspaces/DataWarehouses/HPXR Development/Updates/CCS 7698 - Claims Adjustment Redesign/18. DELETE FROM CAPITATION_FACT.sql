use HPXR

delete
from CAPITATION_FACT
where isnull(CLAIM_ID,'') <> ''