-- ============================================================================
-- CHECK YOUR FACTS DATABASE
-- ============================================================================
-- Run these queries in Supabase SQL Editor to verify your facts were imported
-- ============================================================================

-- 1. Count total facts
SELECT COUNT(*) as total_facts FROM facts;

-- 2. Count active facts
SELECT COUNT(*) as active_facts FROM facts WHERE is_active = true;

-- 3. View all facts (first 20)
SELECT id, text, category, created_at 
FROM facts 
WHERE is_active = true 
ORDER BY created_at DESC 
LIMIT 20;

-- 4. View facts by category
SELECT category, COUNT(*) as count 
FROM facts 
WHERE is_active = true 
GROUP BY category 
ORDER BY count DESC;

-- 5. View recent facts with details
SELECT 
    text,
    category,
    subcategory,
    era,
    region,
    novelty_score,
    created_at
FROM facts 
WHERE is_active = true 
ORDER BY created_at DESC 
LIMIT 10;

-- 6. Check if engagement records were created
SELECT COUNT(*) as engagement_records FROM fact_engagement;

-- 7. Check if versions were created
SELECT COUNT(*) as version_records FROM fact_versions;

