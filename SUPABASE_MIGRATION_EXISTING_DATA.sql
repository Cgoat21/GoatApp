-- Migration Script for Existing Data
-- Run this AFTER running SUPABASE_COMPLETE_SCHEMA.sql
-- This script populates new fields and initializes new tables with existing data

-- ============================================================================
-- Step 1: Populate char_count and word_count for existing facts
-- ============================================================================

UPDATE facts 
SET char_count = LENGTH(text),
    word_count = array_length(string_to_array(trim(text), ' '), 1)
WHERE char_count IS NULL OR word_count IS NULL;

-- ============================================================================
-- Step 2: Create fact_sources from existing source fields
-- ============================================================================

-- Insert unique sources from existing facts
INSERT INTO fact_sources (url, source_type, source_name, verification_status, created_at)
SELECT DISTINCT
    source as url,
    CASE 
        WHEN source LIKE '%youtube.com%' OR source LIKE '%youtu.be%' THEN 'video'
        WHEN source LIKE '%.edu%' OR source LIKE '%research%' THEN 'research'
        WHEN source LIKE '%.org%' OR source LIKE '%.gov%' THEN 'article'
        WHEN source LIKE '%.com%' OR source LIKE '%.net%' THEN 'website'
        ELSE 'website'
    END as source_type,
    NULL as source_name,
    'pending' as verification_status,
    NOW() as created_at
FROM facts
WHERE source IS NOT NULL 
  AND source != ''
  AND source NOT IN (SELECT url FROM fact_sources);

-- Link facts to sources
UPDATE facts f
SET source_id = fs.id
FROM fact_sources fs
WHERE f.source = fs.url
  AND f.source_id IS NULL;

-- ============================================================================
-- Step 3: Initialize fact_engagement for all existing facts
-- ============================================================================

INSERT INTO fact_engagement (fact_id, view_count, like_count, save_count, share_count, trending_score, last_engaged_at, updated_at)
SELECT 
    id as fact_id,
    0 as view_count,
    0 as like_count,
    0 as save_count,
    0 as share_count,
    0 as trending_score,
    created_at as last_engaged_at,
    NOW() as updated_at
FROM facts
WHERE id NOT IN (SELECT fact_id FROM fact_engagement);

-- ============================================================================
-- Step 4: Set default rarity_base and rarity_current
-- ============================================================================

UPDATE facts
SET rarity_base = COALESCE(novelty_score, 50),
    rarity_current = COALESCE(novelty_score, 50)
WHERE rarity_base IS NULL OR rarity_current IS NULL;

-- ============================================================================
-- Step 5: Migrate existing tags[] array to fact_tags and fact_tag_assignments
-- ============================================================================

-- Create tags from existing tags arrays
INSERT INTO fact_tags (id, name, type, parent_category, created_at)
SELECT DISTINCT
    gen_random_uuid() as id,
    unnest(tags) as name,
    'topic' as type,
    NULL as parent_category,
    NOW() as created_at
FROM facts
WHERE tags IS NOT NULL 
  AND array_length(tags, 1) > 0
  AND unnest(tags) NOT IN (SELECT name FROM fact_tags);

-- Create tag assignments
INSERT INTO fact_tag_assignments (fact_id, tag_id, assigned_at)
SELECT DISTINCT
    f.id as fact_id,
    ft.id as tag_id,
    NOW() as assigned_at
FROM facts f
CROSS JOIN LATERAL unnest(f.tags) as tag_name
JOIN fact_tags ft ON ft.name = tag_name
WHERE f.tags IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM fact_tag_assignments fta 
      WHERE fta.fact_id = f.id AND fta.tag_id = ft.id
  );

-- ============================================================================
-- Step 6: Create initial version for all existing facts
-- ============================================================================

INSERT INTO fact_versions (fact_id, version_number, text, changed_fields, created_at)
SELECT 
    id as fact_id,
    1 as version_number,
    text,
    '{}'::jsonb as changed_fields,
    created_at
FROM facts
WHERE id NOT IN (SELECT fact_id FROM fact_versions);

-- ============================================================================
-- Step 7: Update current_version for all facts
-- ============================================================================

UPDATE facts
SET current_version = 1
WHERE current_version IS NULL;

-- ============================================================================
-- Verification Queries
-- ============================================================================

-- Check counts
DO $$
DECLARE
    facts_count INTEGER;
    engagement_count INTEGER;
    sources_count INTEGER;
    tags_count INTEGER;
    versions_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO facts_count FROM facts;
    SELECT COUNT(*) INTO engagement_count FROM fact_engagement;
    SELECT COUNT(*) INTO sources_count FROM fact_sources;
    SELECT COUNT(*) INTO tags_count FROM fact_tags;
    SELECT COUNT(*) INTO versions_count FROM fact_versions;
    
    RAISE NOTICE 'Migration complete!';
    RAISE NOTICE 'Facts: %', facts_count;
    RAISE NOTICE 'Engagement records: %', engagement_count;
    RAISE NOTICE 'Sources: %', sources_count;
    RAISE NOTICE 'Tags: %', tags_count;
    RAISE NOTICE 'Versions: %', versions_count;
END $$;

