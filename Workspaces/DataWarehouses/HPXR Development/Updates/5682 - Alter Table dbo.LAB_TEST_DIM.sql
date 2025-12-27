ALTER TABLE dbo.LAB_TEST_DIM
ADD LAB_TEST_ABNORMAL_FLAG VARCHAR(1)


---- Set flag to empty string so lookup
---- will not insert new rows for existing tests
UPDATE L
SET LAB_TEST_ABNORMAL_FLAG = ''
FROM dbo.LAB_TEST_DIM L
WHERE LAB_TEST_ABNORMAL_FLAG IS NULL