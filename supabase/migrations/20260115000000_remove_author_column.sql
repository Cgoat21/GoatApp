-- Remove author column from facts table
-- Author column is not needed as facts are not quotes

ALTER TABLE facts DROP COLUMN IF EXISTS author;
