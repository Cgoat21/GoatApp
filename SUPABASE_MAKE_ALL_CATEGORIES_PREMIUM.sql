-- Make All Categories Premium Except General
-- Run this in your Supabase SQL Editor
-- Project: https://qbccwvppuwbucxksazpg.supabase.co

-- ============================================================================
-- STEP 1: Ensure General category exists with is_premium = false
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
-- STEP 2: Update all other categories to is_premium = true
-- ============================================================================

UPDATE category_metadata
SET 
    is_premium = true,
    updated_at = NOW()
WHERE category_name != 'General';

-- ============================================================================
-- STEP 3: Verify the changes
-- ============================================================================

-- Show all categories with their premium status
SELECT 
    category_name,
    topic_id,
    icon_name,
    is_premium,
    is_featured,
    display_order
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
