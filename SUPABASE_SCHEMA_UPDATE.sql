-- Supabase Facts Table Schema Update
-- Rabbit-Hole Content Strategy Schema
-- Run this in your Supabase SQL Editor

-- Add new columns to existing facts table
ALTER TABLE facts 
ADD COLUMN IF NOT EXISTS subcategory TEXT,
ADD COLUMN IF NOT EXISTS era TEXT CHECK (era IN ('Ancient', 'Medieval', 'Early Modern', 'Industrial', 'Modern')),
ADD COLUMN IF NOT EXISTS region TEXT CHECK (region IN ('Europe', 'Asia', 'Africa', 'Americas', 'Middle East', 'Global')),
ADD COLUMN IF NOT EXISTS novelty_score INTEGER CHECK (novelty_score >= 1 AND novelty_score <= 100),
ADD COLUMN IF NOT EXISTS difficulty INTEGER CHECK (difficulty >= 1 AND difficulty <= 5),
ADD COLUMN IF NOT EXISTS text_hash TEXT UNIQUE,
ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS review_status TEXT DEFAULT 'pending';

-- Create unique index on text_hash for de-duplication
CREATE UNIQUE INDEX IF NOT EXISTS idx_facts_text_hash ON facts(text_hash) WHERE text_hash IS NOT NULL;

-- Create index for novelty_score (for filtering high-quality facts)
CREATE INDEX IF NOT EXISTS idx_facts_novelty_score ON facts(novelty_score) WHERE novelty_score >= 70;

-- Create index for era and region (for filtering)
CREATE INDEX IF NOT EXISTS idx_facts_era ON facts(era);
CREATE INDEX IF NOT EXISTS idx_facts_region ON facts(region);

-- Create index for subcategory (for rabbit-hole navigation)
CREATE INDEX IF NOT EXISTS idx_facts_subcategory ON facts(subcategory);

-- Create composite index for active, high-novelty facts
CREATE INDEX IF NOT EXISTS idx_facts_active_novel ON facts(is_active, novelty_score) 
WHERE is_active = true AND novelty_score >= 70;

-- Function to auto-generate text_hash on insert/update
CREATE OR REPLACE FUNCTION generate_text_hash()
RETURNS TRIGGER AS $$
BEGIN
    -- Normalize text: lowercase, trim, remove extra spaces
    NEW.text_hash := encode(
        digest(
            lower(trim(regexp_replace(NEW.text, '\s+', ' ', 'g'))),
            'sha256'
        ),
        'hex'
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-generate text_hash
DROP TRIGGER IF EXISTS trigger_generate_text_hash ON facts;
CREATE TRIGGER trigger_generate_text_hash
    BEFORE INSERT OR UPDATE OF text ON facts
    FOR EACH ROW
    WHEN (NEW.text_hash IS NULL OR OLD.text IS DISTINCT FROM NEW.text)
    EXECUTE FUNCTION generate_text_hash();

-- Update existing facts to generate text_hash
UPDATE facts 
SET text_hash = encode(
    digest(
        lower(trim(regexp_replace(text, '\s+', ' ', 'g'))),
        'sha256'
    ),
    'hex'
)
WHERE text_hash IS NULL;

-- Comments for documentation
COMMENT ON COLUMN facts.subcategory IS 'Rabbit-hole subcategory for deeper exploration';
COMMENT ON COLUMN facts.era IS 'Historical era: Ancient, Medieval, Early Modern, Industrial, Modern';
COMMENT ON COLUMN facts.region IS 'Geographic region: Europe, Asia, Africa, Americas, Middle East, Global';
COMMENT ON COLUMN facts.novelty_score IS 'Novelty score 1-100. Higher = more surprising/unknown. Filter >= 70';
COMMENT ON COLUMN facts.difficulty IS 'Difficulty level 1-5. 1=Easy, 5=Expert';
COMMENT ON COLUMN facts.text_hash IS 'SHA256 hash of normalized text for de-duplication';
COMMENT ON COLUMN facts.is_active IS 'Whether fact is active and should be shown';
COMMENT ON COLUMN facts.review_status IS 'Review status: pending, approved, rejected';

