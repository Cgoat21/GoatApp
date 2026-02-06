-- Populate wallpaper_catalog table with initial wallpaper data
-- NOTE: Actual image files must be uploaded to Supabase Storage bucket "wallpapers" manually
-- The storage_path should match the filename in the storage bucket

-- Free wallpaper
INSERT INTO wallpaper_catalog (name, storage_path, is_premium, text_color, display_order)
VALUES 
    ('Pink Tie Dye', 'wallpaper_orange_tiedye.jpg', false, '#FFFFFF', 0)
ON CONFLICT (storage_path) DO NOTHING;

-- Nature/Photo wallpapers (PREMIUM)
INSERT INTO wallpaper_catalog (name, storage_path, is_premium, text_color, display_order)
VALUES 
    ('Mountain Road', 'wallpaper_mountain_road.jpg', true, '#FFFFFF', 10),
    ('Cherry Blossoms', 'wallpaper_cherry_blossoms.jpg', true, '#FFFFFF', 11),
    ('Stormy Beach', 'wallpaper_stormy_beach.jpg', true, '#FFFFFF', 12),
    ('Flower Sky', 'wallpaper_flower_sky.jpg', true, '#FFFFFF', 13),
    ('Autumn Orange', 'wallpaper_autumn_orange.jpg', true, '#FFFFFF', 14),
    ('Distant Lighthouse', 'wallpaper_distant_lighthouse.jpg', true, '#FFFFFF', 15),
    ('Lone Flower', 'wallpaper_lone_flower.jpg', true, '#FFFFFF', 16),
    ('Mountain Peak', 'wallpaper_mountain_peak.jpg', true, '#FFFFFF', 17),
    ('Tree Night Sky', 'wallpaper_tree_night_sky.jpg', true, '#FFFFFF', 18),
    ('Simple Landscape', 'wallpaper_simple_landscape.png', true, '#FFFFFF', 19)
ON CONFLICT (storage_path) DO NOTHING;

-- Abstract/Color wallpapers (PREMIUM)
INSERT INTO wallpaper_catalog (name, storage_path, is_premium, text_color, display_order)
VALUES 
    ('Dim Lightbulbs', 'wallpaper_dim_lightbulbs.jpg', true, '#FFFFFF', 20),
    ('Realistic Planets', 'wallpaper_realistic_planets.png', true, '#FFFFFF', 21),
    ('Orange Gradient', 'wallpaper_orange_gradient.jpg', true, '#FFFFFF', 22),
    ('Purple Flow', 'wallpaper_purple_flow.png', true, '#FFFFFF', 23),
    ('Flowing Lines', 'wallpaper_red_lines.jpg', true, '#FFFFFF', 24)
ON CONFLICT (storage_path) DO NOTHING;
