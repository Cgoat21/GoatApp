-- Link Facts to Sources SQL for GoatApp
-- This file contains UPDATE statements to link all facts to their verified sources
-- Run this AFTER running SUPABASE_SOURCE_VERIFICATION.sql
-- Project: https://qbccwvppuwbucxksazpg.supabase.co

-- ============================================================================
-- LINK ALL FACTS TO THEIR VERIFIED SOURCES
-- ============================================================================

-- Note: This uses fact IDs to link facts to sources for precise matching
-- Fact IDs are from the current database

-- 1. Human brain 86 billion neurons
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nature.com/articles/nature12262'
    LIMIT 1
)
WHERE id = 'b33e455e-53bb-4fa3-8bba-9eb27ffde240'
   AND source_id IS NULL;

-- 2. Henri Becquerel - radioactivity (1896)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/physics/1903/becquerel/facts/'
    LIMIT 1
)
WHERE id = '4d91092d-6307-4881-8b92-fc7d76073b2c'
   AND source_id IS NULL;

-- 3. Percy Spencer - microwave oven (1945)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.ieee.org/about/ieee-history-center/biographies/percy-spencer.html'
    LIMIT 1
)
WHERE id = '41a7dd4b-865a-47ad-b465-4309e4cd29c3'
   AND source_id IS NULL;

-- 4. Alexander Fleming - penicillin (1928)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/medicine/1945/fleming/facts/'
    LIMIT 1
)
WHERE id = '34efba4a-ddab-4227-a448-8ce04e2e850a'
   AND source_id IS NULL;

-- 5. Arno Penzias & Robert Wilson - cosmic microwave background (1964)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/physics/1978/penzias/facts/'
    LIMIT 1
)
WHERE id = 'e45a2010-f61e-4a11-a96d-0a273d20da64'
   AND source_id IS NULL;

-- 6. Pierre & Jacques Curie - piezoelectricity (1880)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.aps.org/publications/apsnews/200712/history.cfm'
    LIMIT 1
)
WHERE id = 'bd4884dc-f134-4392-8a9e-fad7d0a5edd6'
   AND source_id IS NULL;

-- 7. William Perkin - purple dye (1856)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.rsc.org/education/eic/issues/2006nov/perkin.asp'
    LIMIT 1
)
WHERE id = '3e73a41f-1d14-4fed-930c-c310f04cd039'
   AND source_id IS NULL;

-- 8. Ernest Rutherford - atomic nucleus (1911)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/chemistry/1908/rutherford/facts/'
    LIMIT 1
)
WHERE id = 'ab0d91cb-2d26-4ab3-bb67-ae3fc3c1a9f3'
   AND source_id IS NULL;

-- 9. Stanley Miller - amino acids (1961/1953)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nature.com/articles/421886a'
    LIMIT 1
)
WHERE id = '86581e55-f5b5-4f85-bcd2-001adf650708'
   AND source_id IS NULL;

-- 10. Wilhelm Röntgen - X-rays (1895)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/physics/1901/rontgen/facts/'
    LIMIT 1
)
WHERE id = 'cffb13b7-d6e3-42b4-84d3-3ba67d713098'
   AND source_id IS NULL;

-- 11. Roy Plunkett - Teflon (1938)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.acs.org/content/acs/en/education/whatischemistry/landmarks/teflon.html'
    LIMIT 1
)
WHERE id = '0e568cf5-120d-4366-94c0-2eb69be634df'
   AND source_id IS NULL;

-- 12. Albert Einstein - time dilation (1905)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/physics/1921/einstein/facts/'
    LIMIT 1
)
WHERE id = 'f3b05b79-340d-4814-90d4-505039345b1c'
   AND source_id IS NULL;

-- 13. Otto Stern - quantized angular momentum (1922)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/physics/1943/stern/facts/'
    LIMIT 1
)
WHERE id = '39f9bd54-9b59-48f5-9afc-af9d32fac7bf'
   AND source_id IS NULL;

-- 14. Dmitri Mendeleev - periodic table gaps (1869)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.rsc.org/periodic-table/history/about'
    LIMIT 1
)
WHERE id = 'cf365e80-8b3a-4254-96f5-04bd8db7af0b'
   AND source_id IS NULL;

-- 15. Heike Kamerlingh Onnes - superconductivity (1908)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/physics/1913/onnes/facts/'
    LIMIT 1
)
WHERE id = '541c4cb3-5110-4f30-acd9-7113676ff1b8'
   AND source_id IS NULL;

-- 16. John Scott Russell - soliton wave (1834)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.aps.org/publications/apsnews/200512/history.cfm'
    LIMIT 1
)
WHERE id = '9f271fb1-ca89-446d-bf29-c493a409c7c8'
   AND source_id IS NULL;

-- 17. Carl Anderson - positron (1932)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nobelprize.org/prizes/physics/1936/anderson/facts/'
    LIMIT 1
)
WHERE id = '1687d04b-e7b6-4a1d-b98e-a32813508518'
   AND source_id IS NULL;

-- 18. Alfred Wegener - continental drift (1912)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nationalgeographic.org/encyclopedia/continental-drift/'
    LIMIT 1
)
WHERE id = '73e013ff-44b6-4540-9e18-bbc23d2b38fe'
   AND source_id IS NULL;

-- 19. Deep-sea hydrothermal vents - chemosynthesis (1970s)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://oceanexplorer.noaa.gov/facts/chemosynthetic.html'
    LIMIT 1
)
WHERE id = 'f53f0908-6e94-4445-8402-a87d5c80540e'
   AND source_id IS NULL;

-- 20. Light pressure (1840)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.aps.org/publications/apsnews/200401/history.cfm'
    LIMIT 1
)
WHERE id = '2af47c09-9226-411b-9a8d-237bf70c001a'
   AND source_id IS NULL;

-- 21. Stephen Hawking - black hole radiation (1974)
UPDATE facts
SET source_id = (
    SELECT id FROM fact_sources 
    WHERE url = 'https://www.nature.com/articles/248030a0'
    LIMIT 1
)
WHERE id = 'e8344292-e6a2-4850-a426-7c4e77c1481c'
   AND source_id IS NULL;

-- ============================================================================
-- VERIFICATION QUERY
-- ============================================================================

-- Check how many facts now have sources linked
SELECT 
    COUNT(*) as total_facts,
    COUNT(source_id) as facts_with_sources,
    COUNT(*) - COUNT(source_id) as facts_without_sources
FROM facts;

-- Show facts with their source URLs
SELECT 
    f.id,
    LEFT(f.text, 50) as fact_preview,
    fs.url as source_url,
    fs.verification_status,
    fs.source_name
FROM facts f
LEFT JOIN fact_sources fs ON f.source_id = fs.id
ORDER BY fs.verification_status DESC, f.created_at DESC;

