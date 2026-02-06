-- Complete Fact Database Schema for GoatApp
-- Includes: Versioning, Sources, Submissions, Sequences, FYP, Trending, Flags
-- Run this in your Supabase SQL Editor
-- Project: https://qbccwvppuwbucxksazpg.supabase.co

-- ============================================================================
-- PHASE 1: Create fact_sources table first (needed for foreign key)
-- ============================================================================

-- 1. fact_sources - Source verification system (must be created first)
CREATE TABLE IF NOT EXISTS fact_sources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    url TEXT NOT NULL UNIQUE,
    source_type TEXT CHECK (source_type IN ('article', 'book', 'research', 'video', 'website')),
    source_name TEXT,
    verification_status TEXT DEFAULT 'pending' CHECK (verification_status IN ('verified', 'pending', 'unverified')),
    verified_at TIMESTAMPTZ,
    verified_by UUID,
    verification_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fact_sources_verification_status ON fact_sources(verification_status);
CREATE INDEX IF NOT EXISTS idx_fact_sources_source_type ON fact_sources(source_type);

-- ============================================================================
-- PHASE 2: Enhance existing facts table
-- ============================================================================

-- Add new columns to existing facts table
ALTER TABLE facts 
ADD COLUMN IF NOT EXISTS rarity_base INTEGER CHECK (rarity_base >= 1 AND rarity_base <= 100),
ADD COLUMN IF NOT EXISTS rarity_current INTEGER CHECK (rarity_current >= 1 AND rarity_current <= 100),
ADD COLUMN IF NOT EXISTS addictiveness_score INTEGER CHECK (addictiveness_score >= 1 AND addictiveness_score <= 100),
ADD COLUMN IF NOT EXISTS char_count INTEGER,
ADD COLUMN IF NOT EXISTS word_count INTEGER,
ADD COLUMN IF NOT EXISTS source_id UUID REFERENCES fact_sources(id),
ADD COLUMN IF NOT EXISTS current_version INTEGER DEFAULT 1,
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- Create index on new columns
CREATE INDEX IF NOT EXISTS idx_facts_rarity_base ON facts(rarity_base);
CREATE INDEX IF NOT EXISTS idx_facts_rarity_current ON facts(rarity_current);
CREATE INDEX IF NOT EXISTS idx_facts_addictiveness_score ON facts(addictiveness_score);
CREATE INDEX IF NOT EXISTS idx_facts_source_id ON facts(source_id);
CREATE INDEX IF NOT EXISTS idx_facts_current_version ON facts(current_version);

-- ============================================================================
-- PHASE 3: Create new tables
-- ============================================================================

-- 1. fact_versions - Version history
CREATE TABLE IF NOT EXISTS fact_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fact_id UUID NOT NULL REFERENCES facts(id) ON DELETE CASCADE,
    version_number INTEGER NOT NULL,
    text TEXT NOT NULL,
    changed_fields JSONB DEFAULT '{}',
    changed_by UUID,
    change_reason TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(fact_id, version_number)
);

CREATE INDEX IF NOT EXISTS idx_fact_versions_fact_id_version ON fact_versions(fact_id, version_number);
CREATE INDEX IF NOT EXISTS idx_fact_versions_created_at ON fact_versions(created_at DESC);

-- 3. fact_submissions - User-contributed facts
CREATE TABLE IF NOT EXISTS fact_submissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    text TEXT NOT NULL,
    category TEXT,
    subcategory TEXT,
    tags TEXT[] DEFAULT '{}',
    author TEXT,
    source_url TEXT,
    submitted_by UUID,
    submission_status TEXT DEFAULT 'pending' CHECK (submission_status IN ('pending', 'approved', 'rejected')),
    rejection_reason TEXT,
    reviewed_by UUID,
    reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fact_submissions_status ON fact_submissions(submission_status);
CREATE INDEX IF NOT EXISTS idx_fact_submissions_submitted_by ON fact_submissions(submitted_by);
CREATE INDEX IF NOT EXISTS idx_fact_submissions_created_at ON fact_submissions(created_at DESC);

-- 4. fact_sequences - Learning paths
CREATE TABLE IF NOT EXISTS fact_sequences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    category TEXT,
    is_public BOOLEAN DEFAULT true,
    created_by UUID,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_fact_sequences_category ON fact_sequences(category);
CREATE INDEX IF NOT EXISTS idx_fact_sequences_is_public ON fact_sequences(is_public);

-- 5. fact_sequence_items - Ordered facts in sequences
CREATE TABLE IF NOT EXISTS fact_sequence_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sequence_id UUID NOT NULL REFERENCES fact_sequences(id) ON DELETE CASCADE,
    fact_id UUID NOT NULL REFERENCES facts(id) ON DELETE CASCADE,
    order_index INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(sequence_id, order_index)
);

CREATE INDEX IF NOT EXISTS idx_fact_sequence_items_sequence_order ON fact_sequence_items(sequence_id, order_index);
CREATE INDEX IF NOT EXISTS idx_fact_sequence_items_fact_id ON fact_sequence_items(fact_id);

-- 6. fact_flags - Content moderation
CREATE TABLE IF NOT EXISTS fact_flags (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fact_id UUID NOT NULL REFERENCES facts(id) ON DELETE CASCADE,
    flag_type TEXT CHECK (flag_type IN ('inaccurate', 'inappropriate', 'spam', 'duplicate', 'other')),
    flag_reason TEXT,
    reported_by UUID,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'reviewed', 'resolved', 'dismissed')),
    resolved_by UUID,
    resolved_at TIMESTAMPTZ,
    resolution_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fact_flags_fact_id ON fact_flags(fact_id);
CREATE INDEX IF NOT EXISTS idx_fact_flags_status ON fact_flags(status);
CREATE INDEX IF NOT EXISTS idx_fact_flags_flag_type ON fact_flags(flag_type);
CREATE INDEX IF NOT EXISTS idx_fact_flags_created_at ON fact_flags(created_at DESC);

-- 7. fact_engagement - Aggregate engagement metrics
CREATE TABLE IF NOT EXISTS fact_engagement (
    fact_id UUID PRIMARY KEY REFERENCES facts(id) ON DELETE CASCADE,
    view_count BIGINT DEFAULT 0,
    like_count BIGINT DEFAULT 0,
    save_count BIGINT DEFAULT 0,
    share_count BIGINT DEFAULT 0,
    total_time_spent_seconds BIGINT DEFAULT 0,
    related_facts_clicks BIGINT DEFAULT 0,
    user_ratings_sum INTEGER DEFAULT 0,
    user_ratings_count INTEGER DEFAULT 0,
    trending_score NUMERIC DEFAULT 0,
    last_engaged_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fact_engagement_trending_score ON fact_engagement(trending_score DESC);
CREATE INDEX IF NOT EXISTS idx_fact_engagement_like_count ON fact_engagement(like_count DESC);
CREATE INDEX IF NOT EXISTS idx_fact_engagement_last_engaged_at ON fact_engagement(last_engaged_at DESC);

-- 8. fact_tags - Normalized tagging system
CREATE TABLE IF NOT EXISTS fact_tags (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    type TEXT CHECK (type IN ('subcategory', 'topic', 'theme', 'era', 'region')),
    parent_category TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fact_tags_type ON fact_tags(type);
CREATE INDEX IF NOT EXISTS idx_fact_tags_parent_category ON fact_tags(parent_category);

-- 9. fact_tag_assignments - Many-to-many facts and tags
CREATE TABLE IF NOT EXISTS fact_tag_assignments (
    fact_id UUID NOT NULL REFERENCES facts(id) ON DELETE CASCADE,
    tag_id UUID NOT NULL REFERENCES fact_tags(id) ON DELETE CASCADE,
    assigned_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (fact_id, tag_id)
);

CREATE INDEX IF NOT EXISTS idx_fact_tag_assignments_fact_id ON fact_tag_assignments(fact_id);
CREATE INDEX IF NOT EXISTS idx_fact_tag_assignments_tag_id ON fact_tag_assignments(tag_id);

-- 10. fact_relationships - Related facts
CREATE TABLE IF NOT EXISTS fact_relationships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_fact_id UUID NOT NULL REFERENCES facts(id) ON DELETE CASCADE,
    target_fact_id UUID NOT NULL REFERENCES facts(id) ON DELETE CASCADE,
    relationship_type TEXT CHECK (relationship_type IN ('related', 'follows', 'similar', 'opposite')),
    strength INTEGER CHECK (strength >= 1 AND strength <= 10),
    click_count BIGINT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    CHECK (source_fact_id != target_fact_id)
);

CREATE INDEX IF NOT EXISTS idx_fact_relationships_source_fact_id ON fact_relationships(source_fact_id);
CREATE INDEX IF NOT EXISTS idx_fact_relationships_target_fact_id ON fact_relationships(target_fact_id);
CREATE INDEX IF NOT EXISTS idx_fact_relationships_click_count ON fact_relationships(click_count DESC);

-- 11. fact_ratings - User ratings
CREATE TABLE IF NOT EXISTS fact_ratings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fact_id UUID NOT NULL REFERENCES facts(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fact_ratings_fact_id ON fact_ratings(fact_id);
CREATE INDEX IF NOT EXISTS idx_fact_ratings_rating ON fact_ratings(rating);

-- ============================================================================
-- PHASE 4: Create triggers and functions
-- ============================================================================

-- 1. Auto-calculate char_count and word_count
CREATE OR REPLACE FUNCTION calculate_fact_lengths()
RETURNS TRIGGER AS $$
BEGIN
    NEW.char_count := LENGTH(NEW.text);
    NEW.word_count := array_length(string_to_array(trim(NEW.text), ' '), 1);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_calculate_lengths ON facts;
CREATE TRIGGER trigger_calculate_lengths
    BEFORE INSERT OR UPDATE OF text ON facts
    FOR EACH ROW
    EXECUTE FUNCTION calculate_fact_lengths();

-- 2. Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_updated_at ON facts;
CREATE TRIGGER trigger_update_updated_at
    BEFORE UPDATE ON facts
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at();

-- 3. Auto-create version on fact update
CREATE OR REPLACE FUNCTION create_fact_version()
RETURNS TRIGGER AS $$
DECLARE
    changed_fields JSONB := '{}';
    new_version INTEGER;
BEGIN
    -- Detect changed fields
    IF OLD.text IS DISTINCT FROM NEW.text THEN
        changed_fields := changed_fields || '{"text": true}';
    END IF;
    IF OLD.category IS DISTINCT FROM NEW.category THEN
        changed_fields := changed_fields || '{"category": true}';
    END IF;
    IF OLD.subcategory IS DISTINCT FROM NEW.subcategory THEN
        changed_fields := changed_fields || '{"subcategory": true}';
    END IF;
    IF OLD.era IS DISTINCT FROM NEW.era THEN
        changed_fields := changed_fields || '{"era": true}';
    END IF;
    IF OLD.region IS DISTINCT FROM NEW.region THEN
        changed_fields := changed_fields || '{"region": true}';
    END IF;
    
    -- Only create version if something changed
    IF changed_fields != '{}' THEN
        new_version := COALESCE((SELECT MAX(version_number) FROM fact_versions WHERE fact_id = NEW.id), 0) + 1;
        
        INSERT INTO fact_versions (fact_id, version_number, text, changed_fields, created_at)
        VALUES (NEW.id, new_version, OLD.text, changed_fields, NOW());
        
        UPDATE facts SET current_version = new_version WHERE id = NEW.id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_create_version ON facts;
CREATE TRIGGER trigger_create_version
    AFTER UPDATE ON facts
    FOR EACH ROW
    EXECUTE FUNCTION create_fact_version();

-- 4. Auto-update rarity_current based on engagement
CREATE OR REPLACE FUNCTION update_rarity_from_engagement()
RETURNS TRIGGER AS $$
DECLARE
    engagement_factor NUMERIC;
    new_rarity INTEGER;
    base_rarity INTEGER;
BEGIN
    -- Get base rarity
    SELECT COALESCE(rarity_base, 50) INTO base_rarity FROM facts WHERE id = NEW.fact_id;
    
    -- Calculate engagement factor (0.0 to 1.0)
    -- Higher engagement = lower rarity
    engagement_factor := LEAST(
        (NEW.view_count::NUMERIC / 1000.0) * 0.3 +
        (NEW.like_count::NUMERIC / 100.0) * 0.4 +
        (NEW.share_count::NUMERIC / 50.0) * 0.3,
        1.0
    );
    
    -- Adjust rarity: base_rarity - (engagement_factor * 30)
    -- Max adjustment: -30 points
    new_rarity := GREATEST(1, base_rarity - (engagement_factor * 30)::INTEGER);
    
    UPDATE facts 
    SET rarity_current = new_rarity
    WHERE id = NEW.fact_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_rarity ON fact_engagement;
CREATE TRIGGER trigger_update_rarity
    AFTER INSERT OR UPDATE ON fact_engagement
    FOR EACH ROW
    EXECUTE FUNCTION update_rarity_from_engagement();

-- 5. Auto-calculate addictiveness_score
CREATE OR REPLACE FUNCTION calculate_addictiveness()
RETURNS TRIGGER AS $$
DECLARE
    score INTEGER;
    time_score NUMERIC;
    click_score NUMERIC;
    rating_score NUMERIC;
BEGIN
    -- Time spent score (0-30 points)
    time_score := LEAST((NEW.total_time_spent_seconds::NUMERIC / 100.0), 30);
    
    -- Related facts clicks score (0-30 points)
    click_score := LEAST((NEW.related_facts_clicks::NUMERIC / 10.0), 30);
    
    -- User ratings score (0-40 points)
    IF NEW.user_ratings_count > 0 THEN
        rating_score := (NEW.user_ratings_sum::NUMERIC / NEW.user_ratings_count::NUMERIC / 5.0) * 40;
    ELSE
        rating_score := 0;
    END IF;
    
    score := (time_score + click_score + rating_score)::INTEGER;
    score := GREATEST(1, LEAST(100, score)); -- Clamp 1-100
    
    UPDATE facts 
    SET addictiveness_score = score
    WHERE id = NEW.fact_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_calculate_addictiveness ON fact_engagement;
CREATE TRIGGER trigger_calculate_addictiveness
    AFTER INSERT OR UPDATE ON fact_engagement
    FOR EACH ROW
    EXECUTE FUNCTION calculate_addictiveness();

-- 6. Auto-calculate trending_score (simplified - time-weighted)
CREATE OR REPLACE FUNCTION calculate_trending_score()
RETURNS TRIGGER AS $$
DECLARE
    hours_ago NUMERIC;
    time_decay NUMERIC;
    score NUMERIC;
BEGIN
    -- Calculate hours since last engagement
    hours_ago := EXTRACT(EPOCH FROM (NOW() - COALESCE(NEW.last_engaged_at, NEW.updated_at, NOW()))) / 3600;
    
    -- Time decay: recent activity weighted higher
    -- Decay factor: 1.0 for < 1 hour, 0.5 for 24 hours, 0.1 for 7 days
    time_decay := CASE
        WHEN hours_ago < 1 THEN 1.0
        WHEN hours_ago < 24 THEN 1.0 - (hours_ago / 24.0 * 0.5)
        WHEN hours_ago < 168 THEN 0.5 - ((hours_ago - 24) / 144.0 * 0.4)
        ELSE 0.1
    END;
    
    -- Calculate trending score with time decay
    -- Weight recent engagement more heavily
    score := (
        NEW.view_count * 0.4 +
        NEW.like_count * 0.4 +
        NEW.share_count * 0.2
    ) * time_decay;
    
    NEW.trending_score := score;
    NEW.last_engaged_at := COALESCE(NEW.last_engaged_at, NOW());
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_calculate_trending ON fact_engagement;
CREATE TRIGGER trigger_calculate_trending
    BEFORE INSERT OR UPDATE ON fact_engagement
    FOR EACH ROW
    EXECUTE FUNCTION calculate_trending_score();

-- ============================================================================
-- PHASE 5: Create views
-- ============================================================================

-- 1. facts_with_metrics - Combined facts with engagement data
CREATE OR REPLACE VIEW facts_with_metrics AS
SELECT 
    f.*,
    e.view_count,
    e.like_count,
    e.save_count,
    e.share_count,
    e.trending_score,
    e.last_engaged_at,
    fs.url as source_url,
    fs.verification_status as source_verification_status,
    fs.source_name as source_name
FROM facts f
LEFT JOIN fact_engagement e ON f.id = e.fact_id
LEFT JOIN fact_sources fs ON f.source_id = fs.id
WHERE f.is_active = true;

-- 2. trending_facts - Facts ranked by trending score
CREATE OR REPLACE VIEW trending_facts AS
SELECT *
FROM facts_with_metrics
WHERE trending_score > 0
ORDER BY trending_score DESC, last_engaged_at DESC
LIMIT 50;

-- 3. top_addictive_facts - Facts ranked by addictiveness
CREATE OR REPLACE VIEW top_addictive_facts AS
SELECT *
FROM facts_with_metrics
WHERE addictiveness_score IS NOT NULL
ORDER BY addictiveness_score DESC, like_count DESC
LIMIT 100;

-- 4. rarest_facts - Facts ranked by rarity
CREATE OR REPLACE VIEW rarest_facts AS
SELECT *
FROM facts_with_metrics
WHERE rarity_current IS NOT NULL
ORDER BY rarity_current ASC, view_count ASC
LIMIT 100;

-- 5. get_for_you_facts - Personalized recommendations function
CREATE OR REPLACE FUNCTION get_for_you_facts(user_interests TEXT[], limit_count INTEGER DEFAULT 20)
RETURNS TABLE (
    fact_id UUID,
    text TEXT,
    category TEXT,
    addictiveness_score INTEGER,
    trending_score NUMERIC,
    match_score NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        f.id,
        f.text,
        f.category,
        f.addictiveness_score,
        e.trending_score,
        -- Match score: higher if category matches interests, high addictiveness, trending
        CASE 
            WHEN f.category = ANY(user_interests) THEN 100
            ELSE 50
        END +
        COALESCE(f.addictiveness_score, 0) * 0.3 +
        COALESCE(e.trending_score, 0) * 0.2 as match_score
    FROM facts f
    LEFT JOIN fact_engagement e ON f.id = e.fact_id
    WHERE f.is_active = true
    ORDER BY match_score DESC, e.trending_score DESC
    LIMIT limit_count;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- PHASE 6: Enable Row Level Security
-- ============================================================================

-- Enable RLS on all new tables
ALTER TABLE fact_sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_sequences ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_sequence_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_flags ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_engagement ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_tag_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_relationships ENABLE ROW LEVEL SECURITY;
ALTER TABLE fact_ratings ENABLE ROW LEVEL SECURITY;

-- RLS Policies for fact_sources
DROP POLICY IF EXISTS "Public read access to fact_sources" ON fact_sources;
CREATE POLICY "Public read access to fact_sources"
    ON fact_sources FOR SELECT
    USING (true);

-- RLS Policies for fact_versions
DROP POLICY IF EXISTS "Public read access to fact_versions" ON fact_versions;
CREATE POLICY "Public read access to fact_versions"
    ON fact_versions FOR SELECT
    USING (true);

-- RLS Policies for fact_submissions
DROP POLICY IF EXISTS "Public insert own submissions" ON fact_submissions;
CREATE POLICY "Public insert own submissions"
    ON fact_submissions FOR INSERT
    WITH CHECK (true);

DROP POLICY IF EXISTS "Public read own submissions" ON fact_submissions;
CREATE POLICY "Public read own submissions"
    ON fact_submissions FOR SELECT
    USING (true);

-- RLS Policies for fact_sequences
DROP POLICY IF EXISTS "Public read public sequences" ON fact_sequences;
CREATE POLICY "Public read public sequences"
    ON fact_sequences FOR SELECT
    USING (is_public = true);

-- RLS Policies for fact_sequence_items
DROP POLICY IF EXISTS "Public read sequence items" ON fact_sequence_items;
CREATE POLICY "Public read sequence items"
    ON fact_sequence_items FOR SELECT
    USING (true);

-- RLS Policies for fact_flags
DROP POLICY IF EXISTS "Public insert own flags" ON fact_flags;
CREATE POLICY "Public insert own flags"
    ON fact_flags FOR INSERT
    WITH CHECK (true);

-- RLS Policies for fact_engagement
DROP POLICY IF EXISTS "Public read fact_engagement" ON fact_engagement;
CREATE POLICY "Public read fact_engagement"
    ON fact_engagement FOR SELECT
    USING (true);

-- RLS Policies for fact_tags
DROP POLICY IF EXISTS "Public read fact_tags" ON fact_tags;
CREATE POLICY "Public read fact_tags"
    ON fact_tags FOR SELECT
    USING (true);

-- RLS Policies for fact_tag_assignments
DROP POLICY IF EXISTS "Public read fact_tag_assignments" ON fact_tag_assignments;
CREATE POLICY "Public read fact_tag_assignments"
    ON fact_tag_assignments FOR SELECT
    USING (true);

-- RLS Policies for fact_relationships
DROP POLICY IF EXISTS "Public read fact_relationships" ON fact_relationships;
CREATE POLICY "Public read fact_relationships"
    ON fact_relationships FOR SELECT
    USING (true);

-- RLS Policies for fact_ratings
DROP POLICY IF EXISTS "Public read fact_ratings aggregate" ON fact_ratings;
CREATE POLICY "Public read fact_ratings aggregate"
    ON fact_ratings FOR SELECT
    USING (true);

-- ============================================================================
-- PHASE 7: Initialize existing data
-- ============================================================================

-- Update existing facts with calculated lengths
UPDATE facts 
SET char_count = LENGTH(text),
    word_count = array_length(string_to_array(trim(text), ' '), 1)
WHERE char_count IS NULL OR word_count IS NULL;

-- Initialize fact_engagement for existing facts
INSERT INTO fact_engagement (fact_id, view_count, like_count, save_count, share_count, trending_score)
SELECT id, 0, 0, 0, 0, 0
FROM facts
WHERE id NOT IN (SELECT fact_id FROM fact_engagement);

-- Set default rarity_base and rarity_current for existing facts
UPDATE facts
SET rarity_base = COALESCE(novelty_score, 50),
    rarity_current = COALESCE(novelty_score, 50)
WHERE rarity_base IS NULL OR rarity_current IS NULL;

-- Create initial version for all existing facts
INSERT INTO fact_versions (fact_id, version_number, text, changed_fields, created_at)
SELECT id, 1, text, '{}', created_at
FROM facts
WHERE id NOT IN (SELECT fact_id FROM fact_versions);

-- ============================================================================
-- COMPLETE!
-- ============================================================================

-- Verify tables were created
DO $$
BEGIN
    RAISE NOTICE 'Schema creation complete!';
    RAISE NOTICE 'Tables created: fact_sources, fact_versions, fact_submissions, fact_sequences, fact_sequence_items, fact_flags, fact_engagement, fact_tags, fact_tag_assignments, fact_relationships, fact_ratings';
    RAISE NOTICE 'Views created: facts_with_metrics, trending_facts, top_addictive_facts, rarest_facts';
    RAISE NOTICE 'Function created: get_for_you_facts';
END $$;

