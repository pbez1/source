
-- =================================
-- Add TAXONOMY_CD column to PROVIDER_DIM.sql
-- Created By: James Hanson
-- Created Date: 2012-04-03
-- 
-- Edits:
-- 2012-04-03: Created Script to add column to table
-- =================================



ALTER TABLE dbo.PROVIDER_DIM
ADD TAXONOMY_CD varchar(20)

