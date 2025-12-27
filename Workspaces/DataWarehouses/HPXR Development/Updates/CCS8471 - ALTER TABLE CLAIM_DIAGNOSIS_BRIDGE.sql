/*

Ticket: CCS 8471


*/


USE HPXR
GO

Alter Table CLAIM_DIAGNOSIS_BRIDGE_INTERMEDIATE_DIM
Alter Column CLAIM_ID varchar(30) not null;
GO

Alter Table CLAIM_DIAGNOSIS_BRIDGE
Alter Column CLAIM_ID varchar(30) not null;
GO

