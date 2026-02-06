-- Final Setup: Make Categories Premium and Ensure General Category Exists
-- Run this in Supabase SQL Editor
-- Project: https://qbccwvppuwbucxksazpg.supabase.co

-- ============================================================================
-- STEP 1: Create/Update General Category (if it doesn't exist)
-- ============================================================================

INSERT INTO category_metadata (category_name, topic_id, icon_name, is_premium, is_featured, display_order)
VALUES (
    'General',
    'general',
    'questionmark.circle.fill',
    false,  -- General is FREE
    true,   -- Featured
    0       -- Top of display order
)
ON CONFLICT (category_name) DO UPDATE
SET 
    topic_id = EXCLUDED.topic_id,
    icon_name = EXCLUDED.icon_name,
    is_premium = false,  -- Ensure General is always free
    is_featured = EXCLUDED.is_featured,
    display_order = EXCLUDED.display_order,
    updated_at = NOW();

-- ============================================================================
-- STEP 2: Update All Other Categories to Premium
-- ============================================================================

UPDATE category_metadata
SET 
    is_premium = true,
    updated_at = NOW()
WHERE category_name != 'General';

-- ============================================================================
-- STEP 3: Verify the Changes
-- ============================================================================

-- Show all categories with their premium status
SELECT 
    category_name,
    topic_id,
    icon_name,
    is_premium,
    is_featured,
    display_order,
    created_at,
    updated_at
FROM category_metadata
ORDER BY 
    CASE WHEN category_name = 'General' THEN 0 ELSE 1 END,
    category_name;

-- Count categories by premium status
SELECT 
    CASE 
        WHEN is_premium = true THEN 'Premium'
        ELSE 'Free'
    END AS status,
    COUNT(*) as count
FROM category_metadata
GROUP BY is_premium
ORDER BY is_premium DESC;

-- ============================================================================
-- STEP 4: Verify Facts (General duplicates should already exist)
-- ============================================================================

-- Count facts by category
SELECT 
    category,
    COUNT(*) as fact_count
FROM facts
WHERE is_active = true
GROUP BY category
ORDER BY fact_count DESC
LIMIT 20;

-- Verify General category has facts
SELECT 
    COUNT(*) as general_fact_count
FROM facts
WHERE category = 'General' 
  AND is_active = true;

-- ============================================================================
-- SUMMARY
-- ============================================================================
-- After running this script:
-- ✓ General category exists with is_premium = false
-- ✓ All other categories have is_premium = true
-- ✓ All facts have General duplicates (already created via Python script)
-- 
-- Total facts in General: ~6,467 (as of last check)
-- All categories except General are now premium
