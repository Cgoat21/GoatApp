# Database Structure Fix and Source Verification - Implementation Instructions

## Overview

This guide will help you implement the complete database schema migration and source verification for all 21 facts in your GoatApp database.

## Prerequisites

- Access to Supabase SQL Editor: https://supabase.com/dashboard/project/qbccwvppuwbucxksazpg/sql
- Current database has 21 facts (verified via REST API)

## Step-by-Step Implementation

### Step 1: Run Complete Schema Migration

1. Open Supabase SQL Editor: https://supabase.com/dashboard/project/qbccwvppuwbucxksazpg/sql
2. Open the file: `SUPABASE_COMPLETE_SCHEMA.sql`
3. Copy the entire contents
4. Paste into Supabase SQL Editor
5. Click "Run" or press Cmd+Enter
6. Wait for completion (should take 10-30 seconds)
7. Verify success: Check for any errors in the output

**What this does:**
- Adds missing columns to `facts` table (rarity_base, rarity_current, addictiveness_score, etc.)
- Creates all new tables (fact_sources, fact_engagement, fact_versions, etc.)
- Creates triggers and functions for auto-calculations
- Creates views for common queries
- Sets up Row Level Security (RLS) policies

### Step 2: Run Data Migration

1. Open the file: `SUPABASE_MIGRATION_EXISTING_DATA.sql`
2. Copy the entire contents
3. Paste into Supabase SQL Editor
4. Click "Run"
5. Wait for completion

**What this does:**
- Populates char_count and word_count for existing facts
- Initializes fact_engagement records for all facts
- Sets default rarity values
- Creates initial fact versions
- Migrates tags to normalized tag system

### Step 3: Insert Verified Sources

1. Open the file: `SUPABASE_SOURCE_VERIFICATION.sql`
2. Copy the entire contents
3. Paste into Supabase SQL Editor
4. Click "Run"
5. Verify: Check the output shows 21 sources inserted

**What this does:**
- Inserts 21 verified source entries into `fact_sources` table
- All sources are from credible institutions (Nobel Prize, scientific organizations, etc.)
- Sets verification_status to 'verified' for all sources

### Step 4: Link Facts to Sources

1. Open the file: `SUPABASE_LINK_FACTS_TO_SOURCES.sql`
2. Copy the entire contents
3. Paste into Supabase SQL Editor
4. Click "Run"
5. Verify: Check the output shows all 21 facts now have source_id

**What this does:**
- Links each fact to its corresponding verified source via source_id
- Uses fact IDs for precise matching
- Updates all 21 facts

### Step 5: Verify Implementation

Run this verification query in Supabase SQL Editor:

```sql
-- Check database structure
SELECT 
    COUNT(*) as total_facts,
    COUNT(source_id) as facts_with_sources,
    COUNT(*) - COUNT(source_id) as facts_without_sources
FROM facts;

-- Check sources
SELECT 
    COUNT(*) as total_sources,
    COUNT(*) FILTER (WHERE verification_status = 'verified') as verified_sources
FROM fact_sources;

-- View facts with their sources
SELECT 
    f.id,
    LEFT(f.text, 60) as fact_preview,
    fs.url as source_url,
    fs.verification_status,
    fs.source_name
FROM facts f
LEFT JOIN fact_sources fs ON f.source_id = fs.id
ORDER BY fs.verification_status DESC, f.created_at DESC;
```

**Expected Results:**
- total_facts: 21
- facts_with_sources: 21
- facts_without_sources: 0
- total_sources: 21
- verified_sources: 21

## Troubleshooting

### Error: "column does not exist"
- **Cause:** Step 1 (schema migration) didn't complete successfully
- **Fix:** Re-run `SUPABASE_COMPLETE_SCHEMA.sql` and check for errors

### Error: "table does not exist"
- **Cause:** Schema migration incomplete
- **Fix:** Re-run `SUPABASE_COMPLETE_SCHEMA.sql`

### Error: "duplicate key value violates unique constraint"
- **Cause:** Sources already inserted
- **Fix:** This is OK - the SQL uses `ON CONFLICT DO NOTHING` to handle duplicates

### Facts not linking to sources
- **Cause:** Fact IDs might have changed
- **Fix:** Check current fact IDs using:
  ```sql
  SELECT id, LEFT(text, 50) FROM facts ORDER BY created_at;
  ```
  Then update `SUPABASE_LINK_FACTS_TO_SOURCES.sql` with correct IDs

## Files Created

1. **SUPABASE_COMPLETE_SCHEMA.sql** - Complete database schema with all tables, triggers, views
2. **SUPABASE_MIGRATION_EXISTING_DATA.sql** - Migrates existing data to new schema
3. **SUPABASE_SOURCE_VERIFICATION.sql** - Inserts 21 verified sources
4. **SUPABASE_LINK_FACTS_TO_SOURCES.sql** - Links all facts to their sources
5. **SOURCE_VERIFICATION_REPORT.md** - Detailed report of all verified sources
6. **IMPLEMENTATION_INSTRUCTIONS.md** - This file

## Next Steps After Implementation

1. ✅ Verify all facts have sources in the app
2. ✅ Test source verification display in UI
3. ✅ Consider adding source verification badges to fact cards
4. ✅ Update app code to display source information
5. ✅ Set up automated source verification for future facts

## Support

If you encounter any issues:
1. Check the error message in Supabase SQL Editor
2. Verify you're running scripts in the correct order
3. Check that all prerequisites are met
4. Review the SOURCE_VERIFICATION_REPORT.md for details

---

**Status:** Ready for Implementation  
**Last Updated:** January 2026

