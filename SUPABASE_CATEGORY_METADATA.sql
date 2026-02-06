-- Category Metadata Table for GoatApp
-- Stores category metadata: topic IDs, icons, premium/featured status
-- Run this in your Supabase SQL Editor
-- Project: https://qbccwvppuwbucxksazpg.supabase.co

-- Create category_metadata table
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

-- Comments for documentation
COMMENT ON TABLE category_metadata IS 'Metadata for fact categories including topic IDs, icons, and premium/featured status';
COMMENT ON COLUMN category_metadata.category_name IS 'Category name matching facts.category';
COMMENT ON COLUMN category_metadata.topic_id IS 'Unique topic identifier (slug format)';
COMMENT ON COLUMN category_metadata.icon_name IS 'SF Symbol name for category icon';
COMMENT ON COLUMN category_metadata.is_premium IS 'Whether category requires premium subscription';
COMMENT ON COLUMN category_metadata.is_featured IS 'Whether category is featured in Free Today section';
