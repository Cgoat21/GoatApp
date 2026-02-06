-- Verification Script for Category Metadata
-- Run this in your Supabase SQL Editor to verify category metadata is correctly populated

-- 1. Check if all categories from facts table have metadata
SELECT 
    f.category,
    CASE 
        WHEN cm.category_name IS NOT NULL THEN '✅ Has metadata'
        ELSE '❌ Missing metadata'
    END AS metadata_status,
    COUNT(DISTINCT f.id) AS fact_count
FROM facts f
LEFT JOIN category_metadata cm ON f.category = cm.category_name
WHERE f.is_active = true
  AND f.category IS NOT NULL
GROUP BY f.category, cm.category_name
ORDER BY fact_count DESC;

-- 2. Verify category counts match
SELECT 
    cm.category_name,
    cm.topic_id,
    cm.icon_name,
    cm.is_premium,
    cm.is_featured,
    COUNT(DISTINCT f.id) AS actual_fact_count
FROM category_metadata cm
LEFT JOIN facts f ON f.category = cm.category_name AND f.is_active = true
GROUP BY cm.category_name, cm.topic_id, cm.icon_name, cm.is_premium, cm.is_featured
ORDER BY actual_fact_count DESC;

-- 3. Check for categories in facts that don't have metadata
SELECT DISTINCT f.category
FROM facts f
LEFT JOIN category_metadata cm ON f.category = cm.category_name
WHERE f.is_active = true
  AND f.category IS NOT NULL
  AND cm.category_name IS NULL
ORDER BY f.category;

-- 4. Check for metadata entries that don't have any facts
SELECT cm.category_name, cm.topic_id
FROM category_metadata cm
LEFT JOIN facts f ON f.category = cm.category_name AND f.is_active = true
WHERE f.id IS NULL
ORDER BY cm.category_name;

-- 5. Summary statistics
SELECT 
    COUNT(DISTINCT f.category) AS total_categories_in_facts,
    COUNT(DISTINCT cm.category_name) AS total_metadata_entries,
    COUNT(DISTINCT CASE WHEN cm.is_premium THEN cm.category_name END) AS premium_categories,
    COUNT(DISTINCT CASE WHEN cm.is_featured THEN cm.category_name END) AS featured_categories
FROM facts f
FULL OUTER JOIN category_metadata cm ON f.category = cm.category_name
WHERE (f.is_active = true OR f.id IS NULL)
  AND (f.category IS NOT NULL OR cm.category_name IS NOT NULL);
