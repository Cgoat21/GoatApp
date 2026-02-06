-- Populate Category Metadata Table
-- Maps existing categories from facts table to topic IDs, icons, and premium/featured status
-- Run this AFTER creating the category_metadata table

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

-- Function to get icon name for category
CREATE OR REPLACE FUNCTION get_category_icon(category_name TEXT)
RETURNS TEXT AS $$
DECLARE
    normalized TEXT;
BEGIN
    normalized := lower(trim(category_name));
    
    -- Icon mapping based on category name
    CASE
        WHEN normalized IN ('animals', 'animal') THEN RETURN 'pawprint.fill';
        WHEN normalized IN ('science', 'math', 'mathematics') THEN RETURN 'atom';
        WHEN normalized IN ('space', 'astronomy') THEN RETURN 'moon.stars.fill';
        WHEN normalized IN ('technology', 'tech') THEN RETURN 'laptopcomputer';
        WHEN normalized IN ('human body', 'humanbody', 'body') THEN RETURN 'figure.stand';
        WHEN normalized IN ('psychology', 'mind') THEN RETURN 'brain.head.profile';
        WHEN normalized IN ('ocean', 'sea') THEN RETURN 'water.waves';
        WHEN normalized IN ('dinosaurs', 'dinosaur') THEN RETURN 'figure.walk';
        WHEN normalized IN ('nature') THEN RETURN 'leaf.fill';
        WHEN normalized IN ('weather') THEN RETURN 'cloud.fill';
        WHEN normalized IN ('history') THEN RETURN 'book.closed.fill';
        WHEN normalized IN ('ancient civilizations', 'ancient') THEN RETURN 'building.columns.fill';
        WHEN normalized IN ('geography') THEN RETURN 'globe';
        WHEN normalized IN ('countries', 'cultures') THEN RETURN 'map.fill';
        WHEN normalized IN ('money', 'finance') THEN RETURN 'dollarsign.circle.fill';
        WHEN normalized IN ('business') THEN RETURN 'briefcase.fill';
        WHEN normalized IN ('economics') THEN RETURN 'chart.line.uptrend.xyaxis';
        WHEN normalized IN ('cars', 'car') THEN RETURN 'car.fill';
        WHEN normalized IN ('aviation') THEN RETURN 'airplane';
        WHEN normalized IN ('sports') THEN RETURN 'sportscourt.fill';
        WHEN normalized IN ('food') THEN RETURN 'fork.knife';
        WHEN normalized IN ('art', 'design') THEN RETURN 'paintbrush.fill';
        WHEN normalized IN ('music') THEN RETURN 'music.note';
        WHEN normalized IN ('movies', 'film') THEN RETURN 'tv.fill';
        WHEN normalized IN ('religion', 'belief', 'faith') THEN RETURN 'book.closed.fill';
        WHEN normalized IN ('philosophy') THEN RETURN 'lightbulb.fill';
        WHEN normalized IN ('weird', 'weird facts') THEN RETURN 'sparkles';
        WHEN normalized IN ('did you know', 'didyouknow', 'general', 'trivia') THEN RETURN 'questionmark.circle.fill';
        WHEN normalized IN ('literature') THEN RETURN 'book.fill';
        ELSE RETURN 'book.fill';
    END CASE;
END;
$$ LANGUAGE plpgsql;

-- Insert category metadata for all unique categories in facts table
INSERT INTO category_metadata (category_name, topic_id, icon_name, is_premium, is_featured, display_order)
SELECT DISTINCT
    f.category AS category_name,
    generate_topic_id(f.category) AS topic_id,
    get_category_icon(f.category) AS icon_name,
    -- Premium categories (from CategoryConfiguration)
    CASE 
        WHEN f.category IN ('Ancient Civilizations', 'Philosophy', 'Economics', 'Aviation') 
        THEN true 
        ELSE false 
    END AS is_premium,
    -- Featured categories (from CategoryConfiguration)
    CASE 
        WHEN f.category IN ('Science', 'Space', 'Animals', 'History', 'Geography', 'Nature', 'Technology') 
        THEN true 
        ELSE false 
    END AS is_featured,
    -- Display order (alphabetical for now)
    ROW_NUMBER() OVER (ORDER BY f.category) AS display_order
FROM facts f
WHERE f.category IS NOT NULL
  AND f.is_active = true
ON CONFLICT (category_name) DO NOTHING;

-- Update display_order for better organization
UPDATE category_metadata
SET display_order = CASE
    WHEN is_featured = true THEN 1
    WHEN is_premium = true THEN 2
    ELSE 3
END * 1000 + ROW_NUMBER() OVER (PARTITION BY 
    CASE
        WHEN is_featured = true THEN 1
        WHEN is_premium = true THEN 2
        ELSE 3
    END
    ORDER BY category_name
);

-- Verify the data
SELECT 
    category_name,
    topic_id,
    icon_name,
    is_premium,
    is_featured,
    display_order
FROM category_metadata
ORDER BY display_order, category_name;
