# Supabase Facts Database Setup

## Step 1: Create Facts Table in Supabase

Run this SQL in your Supabase SQL Editor:

```sql
-- Create facts table
CREATE TABLE IF NOT EXISTS facts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    text TEXT NOT NULL,
    category TEXT,
    tags TEXT[] DEFAULT '{}',
    author TEXT,
    source TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index for faster category queries
CREATE INDEX IF NOT EXISTS idx_facts_category ON facts(category);

-- Create index for faster text search (optional)
CREATE INDEX IF NOT EXISTS idx_facts_text_search ON facts USING gin(to_tsvector('english', text));

-- Enable Row Level Security (RLS)
ALTER TABLE facts ENABLE ROW LEVEL SECURITY;

-- Allow anyone to read facts (public read access)
CREATE POLICY "Facts are viewable by everyone"
    ON facts FOR SELECT
    USING (true);

-- Optional: Allow authenticated users to insert facts
CREATE POLICY "Authenticated users can insert facts"
    ON facts FOR INSERT
    TO authenticated
    WITH CHECK (true);

-- Optional: Allow authenticated users to update facts
CREATE POLICY "Authenticated users can update facts"
    ON facts FOR UPDATE
    TO authenticated
    USING (true);
```

## Step 2: Import Your Existing Facts

You can import facts from your JSON files using the Supabase dashboard:

1. Go to Supabase Dashboard → Table Editor → `facts`
2. Click "Insert" → "Import data from CSV/JSON"
3. Or use the SQL Editor to bulk insert:

```sql
-- Example: Insert a fact
INSERT INTO facts (text, category, tags, author, source)
VALUES (
    'Honey never spoils. Archaeologists have found 3000-year-old honey that''s still edible.',
    'Food',
    ARRAY['history', 'science', 'preservation'],
    NULL,
    NULL
);
```

## Step 3: Verify Setup

1. Check that `FactService.shared.fetchAllFacts()` works
2. Verify facts appear in your app
3. Check that widget sync works

## Table Schema

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key (auto-generated) |
| `text` | TEXT | The fact text (required) |
| `category` | TEXT | Category name (optional) |
| `tags` | TEXT[] | Array of tags (optional) |
| `author` | TEXT | Author name (optional) |
| `source` | TEXT | Source URL or name (optional) |
| `created_at` | TIMESTAMPTZ | Creation timestamp (auto) |

## Notes

- Facts are publicly readable (no auth required)
- Only authenticated users can insert/update (if you enable those policies)
- The app falls back to JSON if Supabase is unavailable
- Widget sync happens automatically when facts load

