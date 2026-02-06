-- ============================================================================
-- BULK IMPORT FACTS - READY TO RUN
-- ============================================================================
-- Copy everything below and paste into Supabase SQL Editor
-- Remove the SELECT statement if you have one above this
-- ============================================================================

INSERT INTO facts (text, category, subcategory, era, region, tags, is_active, review_status, novelty_score, rarity_base, rarity_current)
VALUES
    ('In 1896, Henri Becquerel accidentally discovered radioactivity when uranium salts fogged photographic plates that were stored in a dark drawer and never exposed to sunlight.', 'Science', 'Physics', 'Modern', 'Europe', ARRAY['radioactivity', 'accidental-discovery', 'photography'], true, 'approved', 85, 50, 50),
    ('In 1945, Percy Spencer noticed a chocolate bar melting in his pocket while working with a magnetron, leading to the invention of the microwave oven.', 'Science', 'Technology', 'Modern', 'Americas', ARRAY['microwave', 'accidental-discovery', 'technology'], true, 'approved', 80, 50, 50),
    ('In 1856, William Perkin accidentally created the first synthetic purple dye while trying to synthesize quinine, revolutionizing the textile industry.', 'Science', 'Chemistry', 'Industrial', 'Europe', ARRAY['chemistry', 'textiles', 'accidental-discovery'], true, 'approved', 75, 50, 50),
    ('In 1911, Ernest Rutherford discovered the atomic nucleus after alpha particles unexpectedly bounced backward from gold foil during an experiment.', 'Science', 'Physics', 'Modern', 'Global', ARRAY['physics', 'atomic-theory', 'nucleus'], true, 'approved', 80, 50, 50),
    ('In 1961, chemist Stanley Miller''s experiment to simulate early Earth accidentally produced amino acids, showing that life''s building blocks could form from simple gases.', 'Science', 'Biology', 'Modern', 'Global', ARRAY['biology', 'origin-of-life', 'amino-acids'], true, 'approved', 85, 50, 50);

-- ============================================================================
-- IMPORTANT: 
-- ============================================================================
-- 1. Make sure you DELETE any SELECT statements above this INSERT
-- 2. Each fact must be on one line (or properly formatted)
-- 3. Use single quotes (') for text
-- 4. Use two single quotes ('') if your text contains an apostrophe
-- 5. End with a semicolon (;)
-- ============================================================================

