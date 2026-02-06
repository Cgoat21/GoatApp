-- ============================================================================
-- BULK IMPORT TEMPLATE - Copy and Customize
-- ============================================================================
-- Instructions:
-- 1. Copy your facts (one per line)
-- 2. Paste them into the VALUES section below
-- 3. Adjust categories as needed
-- 4. Run in Supabase SQL Editor

INSERT INTO facts (text, category, is_active, review_status, novelty_score, rarity_base, rarity_current)
VALUES
    -- Paste your facts here, replacing the examples:
    ('In 1856, William Perkin accidentally created the first synthetic purple dye while trying to synthesize quinine, revolutionizing the textile industry.', 'Science', true, 'approved', 75, 50, 50),
    ('In 1911, Ernest Rutherford discovered the atomic nucleus after alpha particles unexpectedly bounced backward from gold foil during an experiment.', 'Science', true, 'approved', 80, 50, 50),
    ('In 1961, chemist Stanley Miller''s experiment to simulate early Earth accidentally produced amino acids, showing that life''s building blocks could form from simple gases.', 'Science', true, 'approved', 85, 50, 50);
    -- Add more facts below...

-- ============================================================================
-- CATEGORY OPTIONS:
-- ============================================================================
-- Science, History, Technology, Psychology, Geography, Literature, 
-- Philosophy, Mathematics, Space, Animals, Nature, Weather, Ancient, 
-- War, Cultures, Money, Business, Economics, Cars, Aviation, Sports, 
-- Food, Art, Music, Movies, Religion, Weird, Did You Know, etc.

-- ============================================================================
-- ERA OPTIONS (optional):
-- ============================================================================
-- 'Ancient', 'Medieval', 'Early Modern', 'Industrial', 'Modern'

-- ============================================================================
-- REGION OPTIONS (optional):
-- ============================================================================
-- 'Europe', 'Asia', 'Africa', 'Americas', 'Middle East', 'Global'

