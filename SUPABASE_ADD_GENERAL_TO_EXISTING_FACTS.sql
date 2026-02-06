-- Add General Category Duplicates for All Existing Facts
-- Run this in your Supabase SQL Editor
-- Project: https://qbccwvppuwbucxksazpg.supabase.co
-- 
-- This script creates duplicate facts with category="General" for all existing facts
-- that don't already have a General duplicate (checked by text_hash)

-- ============================================================================
-- STEP 1: Insert General duplicates for all facts that don't already have one
-- ============================================================================

INSERT INTO facts (
    text,
    category,
    subcategory,
    era,
    region,
    tags,
    is_active,
    review_status,
    novelty_score,
    rarity_base,
    rarity_current,
    difficulty,
    text_hash
)
SELECT 
    f.text,
    'General' AS category,  -- Set category to General
    f.subcategory,
    f.era,
    f.region,
    f.tags,
    f.is_active,
    f.review_status,
    f.novelty_score,
    f.rarity_base,
    f.rarity_current,
    f.difficulty,
    f.text_hash  -- Same text_hash (will be auto-generated if NULL)
FROM facts f
WHERE f.category != 'General'  -- Only process non-General facts
  AND f.is_active = true  -- Only active facts
  AND NOT EXISTS (
    -- Check if a General duplicate already exists (by text_hash)
    SELECT 1 
    FROM facts f2 
    WHERE f2.text_hash = f.text_hash 
      AND f2.category = 'General'
      AND f2.is_active = true
  );

-- ============================================================================
-- STEP 2: Verify the results
-- ============================================================================

-- Count facts by category
SELECT 
    category,
    COUNT(*) as fact_count
FROM facts
WHERE is_active = true
GROUP BY category
ORDER BY 
    CASE WHEN category = 'General' THEN 0 ELSE 1 END,
    category;

-- Show sample General facts
SELECT 
    text,
    category,
    created_at
FROM facts
WHERE category = 'General'
  AND is_active = true
ORDER BY created_at DESC
LIMIT 10;
