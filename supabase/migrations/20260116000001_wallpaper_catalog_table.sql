-- Create wallpaper_catalog table to store wallpaper metadata
-- This table stores metadata about wallpapers, while actual images are in Supabase Storage

CREATE TABLE IF NOT EXISTS wallpaper_catalog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    storage_path TEXT NOT NULL UNIQUE, -- Path in Supabase Storage (e.g., "wallpaper_orange_tiedye.jpg")
    is_premium BOOLEAN DEFAULT false,
    text_color TEXT DEFAULT '#FFFFFF', -- Hex color code for text overlay
    display_order INTEGER DEFAULT 0, -- For sorting wallpapers
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for common queries
CREATE INDEX IF NOT EXISTS idx_wallpaper_display_order ON wallpaper_catalog(display_order);
CREATE INDEX IF NOT EXISTS idx_wallpaper_premium ON wallpaper_catalog(is_premium);
CREATE INDEX IF NOT EXISTS idx_wallpaper_created_at ON wallpaper_catalog(created_at DESC);

-- Enable Row Level Security
ALTER TABLE wallpaper_catalog ENABLE ROW LEVEL SECURITY;

-- Create policy for public read access (everyone can see available wallpapers)
CREATE POLICY "Wallpapers are viewable by everyone"
ON wallpaper_catalog FOR SELECT
USING (true);

-- Create policy for authenticated inserts (admin only - adjust as needed)
CREATE POLICY "Authenticated users can insert wallpapers"
ON wallpaper_catalog FOR INSERT
TO authenticated
WITH CHECK (true);

-- Create policy for authenticated updates (admin only - adjust as needed)
CREATE POLICY "Authenticated users can update wallpapers"
ON wallpaper_catalog FOR UPDATE
TO authenticated
USING (true);

-- Create policy for authenticated deletes (admin only - adjust as needed)
CREATE POLICY "Authenticated users can delete wallpapers"
ON wallpaper_catalog FOR DELETE
TO authenticated
USING (true);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_wallpaper_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to automatically update updated_at
CREATE TRIGGER update_wallpaper_catalog_updated_at
BEFORE UPDATE ON wallpaper_catalog
FOR EACH ROW
EXECUTE FUNCTION update_wallpaper_updated_at();
