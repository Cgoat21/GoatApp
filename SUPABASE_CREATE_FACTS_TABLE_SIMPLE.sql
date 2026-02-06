-- Supabase Facts Table Creation Script (Simplified)
-- Run this in your Supabase SQL Editor
-- Project: https://qbccwvppuwbucxksazpg.supabase.co

-- Step 1: Create the facts table
CREATE TABLE IF NOT EXISTS facts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    text TEXT NOT NULL,
    category TEXT,
    tags TEXT[] DEFAULT '{}',
    author TEXT,
    source TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    subcategory TEXT,
    era TEXT,
    region TEXT,
    novelty_score INTEGER,
    difficulty INTEGER,
    text_hash TEXT,
    is_active BOOLEAN DEFAULT true,
    review_status TEXT DEFAULT 'pending'
);

-- Step 2: Create indexes
CREATE INDEX IF NOT EXISTS idx_facts_category ON facts(category);
CREATE INDEX IF NOT EXISTS idx_facts_created_at ON facts(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_facts_is_active ON facts(is_active);

-- Step 3: Enable Row Level Security
ALTER TABLE facts ENABLE ROW LEVEL SECURITY;

-- Step 4: Create policy for public read access
DROP POLICY IF EXISTS "Allow public read access to active facts" ON facts;
CREATE POLICY "Allow public read access to active facts"
    ON facts
    FOR SELECT
    USING (is_active = true);

-- Step 5: Create policy for inserts (allow anyone to insert for now)
DROP POLICY IF EXISTS "Allow public insert facts" ON facts;
CREATE POLICY "Allow public insert facts"
    ON facts
    FOR INSERT
    WITH CHECK (true);

-- Step 6: Insert a test fact
INSERT INTO facts (text, category, is_active, review_status, novelty_score)
VALUES (
    'The human brain contains approximately 86 billion neurons.',
    'Science',
    true,
    'approved',
    75
);

