-- ============================================================================
-- SIMPLE BULK IMPORT - Just Text and Category
-- ============================================================================
-- Use this if you want the simplest version (no subcategory, era, region, tags)
-- ============================================================================

INSERT INTO facts (text, category, is_active, review_status)
VALUES
    ('In 1896, Henri Becquerel accidentally discovered radioactivity when uranium salts fogged photographic plates that were stored in a dark drawer and never exposed to sunlight.', 'Science', true, 'approved'),
    ('In 1945, Percy Spencer noticed a chocolate bar melting in his pocket while working with a magnetron, leading to the invention of the microwave oven.', 'Science', true, 'approved'),
    ('In 1856, William Perkin accidentally created the first synthetic purple dye while trying to synthesize quinine, revolutionizing the textile industry.', 'Science', true, 'approved'),
    ('In 1911, Ernest Rutherford discovered the atomic nucleus after alpha particles unexpectedly bounced backward from gold foil during an experiment.', 'Science', true, 'approved'),
    ('In 1961, chemist Stanley Miller''s experiment to simulate early Earth accidentally produced amino acids, showing that life''s building blocks could form from simple gases.', 'Science', true, 'approved');

-- ============================================================================
-- TO ADD MORE FACTS:
-- ============================================================================
-- 1. Add a comma after the last fact
-- 2. Add your new fact on a new line
-- 3. Make sure the last fact ends with a semicolon (;)
-- ============================================================================

