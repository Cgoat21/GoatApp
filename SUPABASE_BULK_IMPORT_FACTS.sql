-- Bulk Import Facts into Supabase
-- Copy and paste your facts below, then run this query in the Supabase SQL Editor

-- Example format: One fact per INSERT statement
-- You can add as many facts as you want

INSERT INTO facts (text, category, is_active, review_status, novelty_score, rarity_base, rarity_current)
VALUES
    -- Paste your facts here, one per line
    ('In 1856, William Perkin accidentally created the first synthetic purple dye while trying to synthesize quinine, revolutionizing the textile industry.', 'Science', true, 'approved', 75, 50, 50),
    ('In 1911, Ernest Rutherford discovered the atomic nucleus after alpha particles unexpectedly bounced backward from gold foil during an experiment.', 'Science', true, 'approved', 80, 50, 50),
    ('In 1961, chemist Stanley Miller''s experiment to simulate early Earth accidentally produced amino acids, showing that life''s building blocks could form from simple gases.', 'Science', true, 'approved', 85, 50, 50);

-- ============================================================================
-- ALTERNATIVE: Bulk Import from a List (Easier for Many Facts)
-- ============================================================================
-- If you have many facts, use this format and just add more lines:

INSERT INTO facts (text, category, is_active, review_status, novelty_score, rarity_base, rarity_current)
VALUES
    ('Your fact text here', 'Science', true, 'approved', 75, 50, 50),
    ('Another fact text here', 'History', true, 'approved', 70, 50, 50),
    ('Yet another fact', 'Technology', true, 'approved', 80, 50, 50);
    -- Add more facts as needed...

-- ============================================================================
-- WITH OPTIONAL FIELDS (More Detailed)
-- ============================================================================
-- If you want to specify more details like era, region, subcategory, tags:

INSERT INTO facts (text, category, subcategory, era, region, tags, is_active, review_status, novelty_score, rarity_base, rarity_current)
VALUES
    ('In 1856, William Perkin accidentally created the first synthetic purple dye while trying to synthesize quinine, revolutionizing the textile industry.', 'Science', 'Chemistry', 'Industrial', 'Europe', ARRAY['chemistry', 'textiles', 'accidental-discovery'], true, 'approved', 75, 50, 50),
    ('In 1911, Ernest Rutherford discovered the atomic nucleus after alpha particles unexpectedly bounced backward from gold foil during an experiment.', 'Science', 'Physics', 'Modern', 'Global', ARRAY['physics', 'atomic-theory', 'nucleus'], true, 'approved', 80, 50, 50),
    ('In 1961, chemist Stanley Miller''s experiment to simulate early Earth accidentally produced amino acids, showing that life''s building blocks could form from simple gases.', 'Science', 'Biology', 'Modern', 'Global', ARRAY['biology', 'origin-of-life', 'amino-acids'], true, 'approved', 85, 50, 50);

-- ============================================================================
-- QUICK BULK IMPORT (Just Text and Category)
-- ============================================================================
-- Simplest version - just fact text and category:

INSERT INTO facts (text, category, is_active, review_status)
VALUES
    ('In 1856, William Perkin accidentally created the first synthetic purple dye while trying to synthesize quinine, revolutionizing the textile industry.', 'Science', true, 'approved'),
    ('In 1911, Ernest Rutherford discovered the atomic nucleus after alpha particles unexpectedly bounced backward from gold foil during an experiment.', 'Science', true, 'approved'),
    ('In 1961, chemist Stanley Miller''s experiment to simulate early Earth accidentally produced amino acids, showing that life''s building blocks could form from simple gases.', 'Science', true, 'approved');

-- ============================================================================
-- NOTES:
-- ============================================================================
-- 1. Use single quotes (') for text strings
-- 2. If your fact text contains a single quote, use two single quotes ('') to escape it
-- 3. Categories should match your existing categories (Science, History, Technology, etc.)
-- 4. The triggers will automatically calculate char_count and word_count
-- 5. The triggers will automatically create version 1 for each fact
-- 6. Set is_active = true to make facts visible
-- 7. Set review_status = 'approved' to skip moderation
-- 8. novelty_score, rarity_base, rarity_current are optional (1-100 scale)

