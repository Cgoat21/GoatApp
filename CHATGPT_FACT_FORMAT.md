# ChatGPT Fact Generation Format & Prompt

## Simple Format for ChatGPT Output

Use this **pipe-separated** format (one fact per line):

```
Fact text here | Category | Subcategory (optional) | Era (optional) | Region (optional) | Tags (comma-separated, optional) | Novelty Score (1-100)
```

### Examples:

```
In 1896, Henri Becquerel accidentally discovered radioactivity when uranium salts fogged photographic plates. | Science | Physics | Modern | Europe | radioactivity,accidental-discovery,photography | 85
Octopuses have three hearts and blue blood. | Science | Biology | Contemporary | Global | animals,biology,anatomy | 75
The human brain uses about 20% of the body's total energy. | Science | Biology | Contemporary | Global | brain,energy,biology | 70
```

## ChatGPT Prompt

Copy and paste this prompt into ChatGPT:

---

**PROMPT:**

```
Generate 50 fascinating, surprising facts that create "rabbit-hole" loops (facts that make people want to learn more). 

Format each fact EXACTLY like this (one per line, pipe-separated):

Fact text | Category | Subcategory | Era | Region | Tags (comma-separated) | Novelty Score (1-100)

REQUIREMENTS:
- Facts should be 1-2 sentences, specific, surprising, and self-contained
- Categories: Science, History, Technology, Psychology, Geography, Literature, Philosophy, Mathematics, Space, Animals, Nature, Food, Art, Music, Movies, Sports, etc.
- Subcategories: Be specific (e.g., Physics, Biology, Chemistry, Ancient History, etc.)
- Era: Ancient, Medieval, Early Modern, Industrial, Modern, Contemporary (or leave blank)
- Region: Europe, Asia, Africa, Americas, Middle East, Global (or leave blank)
- Tags: 2-5 relevant tags, comma-separated, no spaces
- Novelty Score: Rate 1-100 (70+ for high-quality, surprising facts)

EXAMPLES:
In 1896, Henri Becquerel accidentally discovered radioactivity when uranium salts fogged photographic plates. | Science | Physics | Modern | Europe | radioactivity,accidental-discovery,photography | 85
Octopuses have three hearts and blue blood. | Science | Biology | Contemporary | Global | animals,biology,anatomy | 75
The word "nerd" was first coined by Dr. Seuss in his 1950 book "If I Ran the Zoo." | Literature | Modern | Americas | words,literature,dr-seuss | 80

Generate 50 facts now, one per line, in this exact format.
```

---

## Even Simpler Format (Just Text + Category)

If you want ChatGPT to output even simpler format:

```
Fact text | Category
```

**Simplified Prompt:**

```
Generate 50 fascinating, surprising facts. Format each fact EXACTLY like this (one per line):

Fact text | Category

Categories: Science, History, Technology, Psychology, Geography, Literature, Philosophy, Mathematics, Space, Animals, Nature, Food, Art, Music, Movies, Sports

Generate 50 facts now, one per line.
```

---

## How to Import

### Option 1: Use the Python Converter Script

1. Copy ChatGPT's output
2. Save it to a file called `facts.txt`
3. Run: `python3 convert_facts_to_sql.py facts.txt`
4. Copy the generated SQL and paste into Supabase SQL Editor

### Option 2: Manual Conversion

1. Copy ChatGPT's output
2. Use the template in `SUPABASE_BULK_IMPORT_TEMPLATE.sql`
3. Convert each line to SQL format manually

### Option 3: Use the Bulk Import Tool

See `BULK_IMPORT_TOOL.md` for a web-based converter.

