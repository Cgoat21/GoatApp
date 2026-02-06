-- Verification Queries for Database Structure and Source Verification
-- Run this AFTER completing all migration steps
-- Project: https://qbccwvppuwbucxksazpg.supabase.co

-- ============================================================================
-- VERIFICATION 1: Database Structure
-- ============================================================================

-- Check if all new columns exist in facts table
SELECT 
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'facts'
  AND column_name IN (
      'rarity_base', 'rarity_current', 'addictiveness_score',
      'char_count', 'word_count', 'source_id', 'current_version', 'updated_at'
  )
ORDER BY column_name;

-- Expected: 8 rows (one for each new column)

-- ============================================================================
-- VERIFICATION 2: New Tables Exist
-- ============================================================================

-- Check if all new tables were created
SELECT 
    table_name,
    (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = t.table_name) as column_count
FROM information_schema.tables t
WHERE table_schema = 'public'
  AND table_name IN (
      'fact_sources', 'fact_versions', 'fact_submissions',
      'fact_sequences', 'fact_sequence_items', 'fact_flags',
      'fact_engagement', 'fact_tags', 'fact_tag_assignments',
      'fact_relationships', 'fact_ratings'
  )
ORDER BY table_name;

-- Expected: 11 rows (one for each new table)

-- ============================================================================
-- VERIFICATION 3: Facts Data
-- ============================================================================

-- Check facts count and source linking
SELECT 
    COUNT(*) as total_facts,
    COUNT(source_id) as facts_with_sources,
    COUNT(*) - COUNT(source_id) as facts_without_sources,
    COUNT(*) FILTER (WHERE rarity_base IS NOT NULL) as facts_with_rarity_base,
    COUNT(*) FILTER (WHERE rarity_current IS NOT NULL) as facts_with_rarity_current,
    COUNT(*) FILTER (WHERE addictiveness_score IS NOT NULL) as facts_with_addictiveness,
    COUNT(*) FILTER (WHERE char_count IS NOT NULL) as facts_with_char_count,
    COUNT(*) FILTER (WHERE word_count IS NOT NULL) as facts_with_word_count
FROM facts;

-- Expected:
-- total_facts: 21
-- facts_with_sources: 21
-- facts_without_sources: 0
-- All other counts: 21

-- ============================================================================
-- VERIFICATION 4: Sources Data
-- ============================================================================

-- Check sources count and verification status
SELECT 
    COUNT(*) as total_sources,
    COUNT(*) FILTER (WHERE verification_status = 'verified') as verified_sources,
    COUNT(*) FILTER (WHERE verification_status = 'pending') as pending_sources,
    COUNT(*) FILTER (WHERE verification_status = 'unverified') as unverified_sources
FROM fact_sources;

-- Expected:
-- total_sources: 21
-- verified_sources: 21
-- pending_sources: 0
-- unverified_sources: 0

-- ============================================================================
-- VERIFICATION 5: Engagement Data
-- ============================================================================

-- Check engagement records for all facts
SELECT 
    COUNT(*) as total_engagement_records,
    COUNT(*) FILTER (WHERE view_count > 0) as facts_with_views,
    COUNT(*) FILTER (WHERE like_count > 0) as facts_with_likes,
    COUNT(*) FILTER (WHERE trending_score > 0) as facts_with_trending_score
FROM fact_engagement;

-- Expected:
-- total_engagement_records: 21 (one for each fact)
-- All other counts: 0 (initialized to 0)

-- ============================================================================
-- VERIFICATION 6: Fact Versions
-- ============================================================================

-- Check version records
SELECT 
    COUNT(*) as total_versions,
    COUNT(DISTINCT fact_id) as facts_with_versions
FROM fact_versions;

-- Expected:
-- total_versions: 21 (initial version for each fact)
-- facts_with_versions: 21

-- ============================================================================
-- VERIFICATION 7: Facts with Sources (Detailed)
-- ============================================================================

-- Show all facts with their source information
SELECT 
    f.id,
    LEFT(f.text, 60) as fact_preview,
    fs.url as source_url,
    fs.verification_status,
    fs.source_name,
    fs.source_type,
    f.rarity_base,
    f.rarity_current,
    f.addictiveness_score,
    f.char_count,
    f.word_count
FROM facts f
LEFT JOIN fact_sources fs ON f.source_id = fs.id
ORDER BY fs.verification_status DESC NULLS LAST, f.created_at DESC;

-- Expected: 21 rows, all with source_url, verification_status = 'verified'

-- ============================================================================
-- VERIFICATION 8: Views Exist
-- ============================================================================

-- Check if views were created
SELECT 
    table_name as view_name
FROM information_schema.views
WHERE table_schema = 'public'
  AND table_name IN (
      'facts_with_metrics', 'trending_facts',
      'top_addictive_facts', 'rarest_facts'
  )
ORDER BY table_name;

-- Expected: 4 rows (one for each view)

-- ============================================================================
-- VERIFICATION 9: Triggers Exist
-- ============================================================================

-- Check if triggers were created
SELECT 
    trigger_name,
    event_object_table as table_name,
    action_timing,
    event_manipulation
FROM information_schema.triggers
WHERE trigger_schema = 'public'
  AND trigger_name IN (
      'trigger_calculate_lengths', 'trigger_update_updated_at',
      'trigger_create_version', 'trigger_update_rarity',
      'trigger_calculate_addictiveness', 'trigger_calculate_trending'
  )
ORDER BY trigger_name;

-- Expected: 6 rows (one for each trigger)

-- ============================================================================
-- VERIFICATION 10: Functions Exist
-- ============================================================================

-- Check if functions were created
SELECT 
    routine_name as function_name,
    routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
  AND routine_name IN (
      'calculate_fact_lengths', 'update_updated_at',
      'create_fact_version', 'update_rarity_from_engagement',
      'calculate_addictiveness', 'calculate_trending_score',
      'get_for_you_facts'
  )
ORDER BY routine_name;

-- Expected: 7 rows (one for each function)

-- ============================================================================
-- SUMMARY REPORT
-- ============================================================================

DO $$
DECLARE
    facts_count INTEGER;
    sources_count INTEGER;
    facts_with_sources INTEGER;
    verified_sources INTEGER;
    engagement_count INTEGER;
    versions_count INTEGER;
BEGIN
    -- Get counts
    SELECT COUNT(*) INTO facts_count FROM facts;
    SELECT COUNT(*) INTO sources_count FROM fact_sources;
    SELECT COUNT(*) INTO facts_with_sources FROM facts WHERE source_id IS NOT NULL;
    SELECT COUNT(*) INTO verified_sources FROM fact_sources WHERE verification_status = 'verified';
    SELECT COUNT(*) INTO engagement_count FROM fact_engagement;
    SELECT COUNT(*) INTO versions_count FROM fact_versions;
    
    -- Print summary
    RAISE NOTICE '========================================';
    RAISE NOTICE 'VERIFICATION SUMMARY';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Total Facts: %', facts_count;
    RAISE NOTICE 'Facts with Sources: %', facts_with_sources;
    RAISE NOTICE 'Total Sources: %', sources_count;
    RAISE NOTICE 'Verified Sources: %', verified_sources;
    RAISE NOTICE 'Engagement Records: %', engagement_count;
    RAISE NOTICE 'Version Records: %', versions_count;
    RAISE NOTICE '========================================';
    
    -- Check if everything is correct
    IF facts_count = 21 AND facts_with_sources = 21 AND verified_sources = 21 THEN
        RAISE NOTICE '✅ ALL VERIFICATIONS PASSED!';
        RAISE NOTICE 'Database structure and source verification complete.';
    ELSE
        RAISE NOTICE '⚠️  SOME VERIFICATIONS FAILED';
        RAISE NOTICE 'Please review the detailed results above.';
    END IF;
END $$;

