-- Complete Category Metadata Setup Script
-- This script creates the table AND populates it with all category metadata
-- Run this in your Supabase SQL Editor
-- Project: https://qbccwvppuwbucxksazpg.supabase.co

-- ============================================================================
-- STEP 1: Create category_metadata table (if it doesn't exist)
-- ============================================================================

CREATE TABLE IF NOT EXISTS category_metadata (
    category_name TEXT PRIMARY KEY,
    topic_id TEXT UNIQUE NOT NULL,
    icon_name TEXT NOT NULL DEFAULT 'book.fill',
    is_premium BOOLEAN DEFAULT false,
    is_featured BOOLEAN DEFAULT false,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE category_metadata ENABLE ROW LEVEL SECURITY;

-- Public read access
DROP POLICY IF EXISTS "Allow public read access to category metadata" ON category_metadata;
CREATE POLICY "Allow public read access to category metadata"
    ON category_metadata FOR SELECT
    USING (true);

-- Indexes for faster lookups
CREATE INDEX IF NOT EXISTS idx_category_metadata_topic_id ON category_metadata(topic_id);
CREATE INDEX IF NOT EXISTS idx_category_metadata_premium ON category_metadata(is_premium);
CREATE INDEX IF NOT EXISTS idx_category_metadata_featured ON category_metadata(is_featured);
CREATE INDEX IF NOT EXISTS idx_category_metadata_display_order ON category_metadata(display_order);

-- ============================================================================
-- STEP 2: Create helper functions for generating topic IDs and icons
-- ============================================================================

-- Function to generate topic ID from category name (slug format)
CREATE OR REPLACE FUNCTION generate_topic_id(category_name TEXT)
RETURNS TEXT AS $$
BEGIN
    RETURN lower(regexp_replace(
        regexp_replace(category_name, '[^a-zA-Z0-9\s]', '', 'g'),
        '\s+', '-', 'g'
    ));
END;
$$ LANGUAGE plpgsql;

-- Function to get icon name for category (comprehensive icon mapping)
CREATE OR REPLACE FUNCTION get_category_icon(category_name TEXT)
RETURNS TEXT AS $$
DECLARE
    normalized TEXT;
BEGIN
    normalized := lower(trim(category_name));
    
    -- Comprehensive icon mapping based on category name
    CASE
        -- Animals & Nature
        WHEN normalized IN ('animals', 'animal') THEN RETURN 'pawprint.fill';
        WHEN normalized IN ('nature', 'ecology') THEN RETURN 'leaf.fill';
        WHEN normalized IN ('biology') THEN RETURN 'leaf.fill';
        WHEN normalized IN ('ocean', 'sea', 'oceanography') THEN RETURN 'water.waves';
        WHEN normalized IN ('dinosaurs', 'dinosaur', 'paleontology') THEN RETURN 'figure.walk';
        
        -- Science & Technology
        WHEN normalized IN ('science', 'physics', 'chemistry') THEN RETURN 'atom';
        WHEN normalized IN ('math', 'mathematics') THEN RETURN 'function';
        WHEN normalized IN ('space', 'astronomy') THEN RETURN 'moon.stars.fill';
        WHEN normalized IN ('technology', 'tech', 'engineering') THEN RETURN 'laptopcomputer';
        WHEN normalized IN ('geology', 'meteorology', 'weather') THEN RETURN 'cloud.fill';
        
        -- Human Sciences
        WHEN normalized IN ('human body', 'humanbody', 'body', 'medicine', 'health') THEN RETURN 'figure.stand';
        WHEN normalized IN ('psychology', 'mind', 'neuroscience') THEN RETURN 'brain.head.profile';
        WHEN normalized IN ('anthropology', 'sociology', 'archaeology') THEN RETURN 'person.3.fill';
        
        -- History & Geography
        WHEN normalized IN ('history') THEN RETURN 'book.closed.fill';
        WHEN normalized IN ('ancient civilizations', 'ancient', 'archaeology') THEN RETURN 'building.columns.fill';
        WHEN normalized IN ('geography') THEN RETURN 'globe';
        WHEN normalized IN ('countries', 'cultures', 'culture') THEN RETURN 'map.fill';
        
        -- Business & Finance
        WHEN normalized IN ('money', 'finance') THEN RETURN 'dollarsign.circle.fill';
        WHEN normalized IN ('business', 'entrepreneurship') THEN RETURN 'briefcase.fill';
        WHEN normalized IN ('economics') THEN RETURN 'chart.line.uptrend.xyaxis';
        
        -- Transportation
        WHEN normalized IN ('cars', 'car', 'automotive') THEN RETURN 'car.fill';
        WHEN normalized IN ('aviation', 'aerospace') THEN RETURN 'airplane';
        
        -- Arts & Entertainment
        WHEN normalized IN ('art', 'design') THEN RETURN 'paintbrush.fill';
        WHEN normalized IN ('music') THEN RETURN 'music.note';
        WHEN normalized IN ('movies', 'film', 'cinema') THEN RETURN 'tv.fill';
        WHEN normalized IN ('theater', 'dance', 'performance') THEN RETURN 'theatermasks.fill';
        WHEN normalized IN ('photography') THEN RETURN 'camera.fill';
        WHEN normalized IN ('gaming', 'games') THEN RETURN 'gamecontroller.fill';
        WHEN normalized IN ('literature', 'books', 'reading') THEN RETURN 'book.fill';
        
        -- Sports & Lifestyle
        WHEN normalized IN ('sports', 'athletics') THEN RETURN 'sportscourt.fill';
        WHEN normalized IN ('food', 'cooking', 'culinary') THEN RETURN 'fork.knife';
        WHEN normalized IN ('fashion', 'style') THEN RETURN 'tshirt.fill';
        
        -- Philosophy & Religion
        WHEN normalized IN ('philosophy') THEN RETURN 'lightbulb.fill';
        WHEN normalized IN ('religion', 'belief', 'faith', 'spirituality') THEN RETURN 'book.closed.fill';
        WHEN normalized IN ('mythology') THEN RETURN 'sparkles';
        
        -- Social & Political
        WHEN normalized IN ('politics', 'government') THEN RETURN 'building.2.fill';
        WHEN normalized IN ('law', 'legal') THEN RETURN 'scale.3d';
        WHEN normalized IN ('language', 'linguistics') THEN RETURN 'text.bubble.fill';
        
        -- General & Misc
        WHEN normalized IN ('weird', 'weird facts', 'strange') THEN RETURN 'sparkles';
        WHEN normalized IN ('did you know', 'didyouknow', 'general', 'trivia', 'fun facts') THEN RETURN 'questionmark.circle.fill';
        WHEN normalized IN ('architecture') THEN RETURN 'building.columns.fill';
        WHEN normalized IN ('invention', 'innovation') THEN RETURN 'lightbulb.fill';
        
        -- Default fallback
        ELSE RETURN 'book.fill';
    END CASE;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- STEP 3: Populate category metadata from existing facts
-- ============================================================================

-- First, clear any existing data (optional - comment out if you want to keep existing)
-- TRUNCATE TABLE category_metadata;

-- Insert category metadata for all unique categories in facts table
INSERT INTO category_metadata (category_name, topic_id, icon_name, is_premium, is_featured, display_order)
SELECT DISTINCT
    f.category AS category_name,
    generate_topic_id(f.category) AS topic_id,
    get_category_icon(f.category) AS icon_name,
    -- Premium categories (high-value, specialized content)
    CASE 
        WHEN f.category IN (
            'Ancient Civilizations', 
            'Philosophy', 
            'Economics', 
            'Aviation',
            'Neuroscience',
            'Archaeology',
            'Anthropology'
        ) THEN true 
        ELSE false 
    END AS is_premium,
    -- Featured categories (popular, free content)
    CASE 
        WHEN f.category IN (
            'Science', 
            'Space', 
            'Animals', 
            'History', 
            'Geography', 
            'Nature', 
            'Technology',
            'Psychology',
            'Biology',
            'Physics',
            'Chemistry'
        ) THEN true 
        ELSE false 
    END AS is_featured,
    -- Initial display order (will be updated below)
    0 AS display_order
FROM facts f
WHERE f.category IS NOT NULL
  AND (f.is_active = true OR f.is_active IS NULL)  -- Handle cases where is_active might be NULL
ON CONFLICT (category_name) DO UPDATE
SET 
    icon_name = EXCLUDED.icon_name,
    is_premium = EXCLUDED.is_premium,
    is_featured = EXCLUDED.is_featured,
    updated_at = NOW();

-- ============================================================================
-- STEP 4: Update display_order for better organization
-- ============================================================================

-- Use a CTE to calculate row numbers, then update
WITH ordered_categories AS (
    SELECT 
        category_name,
        CASE
            WHEN is_featured = true THEN 1
            WHEN is_premium = true THEN 2
            ELSE 3
        END AS priority_group,
        ROW_NUMBER() OVER (
            PARTITION BY 
                CASE
                    WHEN is_featured = true THEN 1
                    WHEN is_premium = true THEN 2
                    ELSE 3
                END
            ORDER BY category_name
        ) AS row_num
    FROM category_metadata
)
UPDATE category_metadata cm
SET display_order = oc.priority_group * 1000 + oc.row_num
FROM ordered_categories oc
WHERE cm.category_name = oc.category_name;

-- ============================================================================
-- STEP 5: Verify the data
-- ============================================================================

-- Show all category metadata
SELECT 
    category_name,
    topic_id,
    icon_name,
    is_premium,
    is_featured,
    display_order,
    created_at
FROM category_metadata
ORDER BY display_order, category_name;

-- Show summary statistics
SELECT 
    COUNT(*) AS total_categories,
    COUNT(*) FILTER (WHERE is_premium = true) AS premium_categories,
    COUNT(*) FILTER (WHERE is_featured = true) AS featured_categories,
    COUNT(*) FILTER (WHERE is_premium = false AND is_featured = false) AS regular_categories
FROM category_metadata;

-- Check for categories in facts that don't have metadata
SELECT DISTINCT f.category AS missing_category
FROM facts f
LEFT JOIN category_metadata cm ON f.category = cm.category_name
WHERE f.category IS NOT NULL
  AND (f.is_active = true OR f.is_active IS NULL)
  AND cm.category_name IS NULL
ORDER BY f.category;
