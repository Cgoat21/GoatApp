-- Complete setup for wallpapers in Supabase
-- This combines all necessary steps to get wallpapers working

-- Step 1: Create wallpaper_catalog table (if not exists)
CREATE TABLE IF NOT EXISTS wallpaper_catalog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    storage_path TEXT NOT NULL UNIQUE,
    is_premium BOOLEAN DEFAULT false,
    text_color TEXT DEFAULT '#FFFFFF',
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_wallpaper_display_order ON wallpaper_catalog(display_order);
CREATE INDEX IF NOT EXISTS idx_wallpaper_premium ON wallpaper_catalog(is_premium);
CREATE INDEX IF NOT EXISTS idx_wallpaper_created_at ON wallpaper_catalog(created_at DESC);

-- Enable RLS
ALTER TABLE wallpaper_catalog ENABLE ROW LEVEL SECURITY;

-- Create policies
DROP POLICY IF EXISTS "Wallpapers are viewable by everyone" ON wallpaper_catalog;
CREATE POLICY "Wallpapers are viewable by everyone"
ON wallpaper_catalog FOR SELECT
USING (true);

DROP POLICY IF EXISTS "Authenticated users can insert wallpapers" ON wallpaper_catalog;
CREATE POLICY "Authenticated users can insert wallpapers"
ON wallpaper_catalog FOR INSERT
TO authenticated
WITH CHECK (true);

-- Step 2: Allow anonymous uploads to storage
DROP POLICY IF EXISTS "Anonymous uploads for wallpapers" ON storage.objects;
CREATE POLICY "Anonymous uploads for wallpapers"
ON storage.objects FOR INSERT
WITH CHECK (
    bucket_id = 'wallpapers'
);

-- Step 3: Populate wallpaper catalog with metadata
INSERT INTO wallpaper_catalog (name, storage_path, is_premium, text_color, display_order)
VALUES 
    ('Pink Tie Dye', 'wallpaper_orange_tiedye.jpg', false, '#FFFFFF', 0),
    ('Mountain Road', 'wallpaper_mountain_road.jpg', true, '#FFFFFF', 10),
    ('Cherry Blossoms', 'wallpaper_cherry_blossoms.jpg', true, '#FFFFFF', 11),
    ('Stormy Beach', 'wallpaper_stormy_beach.jpg', true, '#FFFFFF', 12),
    ('Flower Sky', 'wallpaper_flower_sky.jpg', true, '#FFFFFF', 13),
    ('Autumn Orange', 'wallpaper_autumn_orange.jpg', true, '#FFFFFF', 14),
    ('Distant Lighthouse', 'wallpaper_distant_lighthouse.jpg', true, '#FFFFFF', 15),
    ('Lone Flower', 'wallpaper_lone_flower.jpg', true, '#FFFFFF', 16),
    ('Mountain Peak', 'wallpaper_mountain_peak.jpg', true, '#FFFFFF', 17),
    ('Tree Night Sky', 'wallpaper_tree_night_sky.jpg', true, '#FFFFFF', 18),
    ('Simple Landscape', 'wallpaper_simple_landscape.png', true, '#FFFFFF', 19),
    ('Dim Lightbulbs', 'wallpaper_dim_lightbulbs.jpg', true, '#FFFFFF', 20),
    ('Realistic Planets', 'wallpaper_realistic_planets.png', true, '#FFFFFF', 21),
    ('Orange Gradient', 'wallpaper_orange_gradient.jpg', true, '#FFFFFF', 22),
    ('Purple Flow', 'wallpaper_purple_flow.png', true, '#FFFFFF', 23),
    ('Flowing Lines', 'wallpaper_red_lines.jpg', true, '#FFFFFF', 24)
ON CONFLICT (storage_path) DO NOTHING;
