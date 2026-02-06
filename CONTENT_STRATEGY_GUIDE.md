# GoatApp Content Strategy: Smart + History Rabbit Hole

## 🎯 The Strategy

Your facts should feel like: **"I didn't know that, and now I want 5 more like it."**

### ❌ Bad Example (Boring Trivia)
> "The Roman Empire fell in 476 AD."

### ✅ Good Example (Rabbit-Hole Fact)
> "For decades after the Western Roman Empire 'fell,' people still paid taxes in its name to officials who no longer existed."

---

## 📚 Category System (Rabbit-Hole Optimized)

### Core Pillars
- **Forgotten Empires** - Lost civilizations and their systems
- **Weird Laws & Banned Things** - Strange historical regulations
- **Ancient Engineering** - Engineering marvels and failures
- **Lost Cities** - Cities that disappeared or were rediscovered
- **History of Everyday Objects** - Origins of common items
- **Accidental Discoveries** - Discoveries made by mistake
- **Failed Inventions** - Inventions that didn't work
- **Medical History Nightmares** - Historical medical practices
- **Exploration Disasters** - Failed expeditions
- **Maps That Lied** - Historical cartographic errors
- **Fake Countries & Phantom Islands** - Places that never existed
- **Cursed Expeditions** - Doomed journeys
- **Language History** - Evolution of languages
- **Bureaucracy Gone Wrong** - Administrative failures
- **War Logistics** - Military supply and organization
- **Timekeeping & Calendars** - How time was measured
- **Money & Economic Weirdness** - Currency and economic oddities
- **Royal Scandals** - Historical royal controversies
- **Religious Schisms** - Religious divisions
- **Colonial Oddities** - Strange colonial practices
- **Espionage History** - Historical spying
- **Propaganda & Hoaxes** - Historical misinformation
- **Technology Before Its Time** - Early tech that failed
- **Legal Systems Through History** - Evolution of law
- **Urban Legends That Were Real** - Myths that were true
- **Lost Manuscripts** - Missing historical documents
- **Archaeological Mysteries** - Unsolved archaeological puzzles
- **Border Disputes** - Historical territorial conflicts
- **Ancient Bureaucracy** - Early administrative systems
- **Trade Routes & Smuggling** - Historical commerce
- **Plagues & Public Health** - Historical disease management
- **Weird Jobs That Existed** - Obsolete professions
- **Political Systems That Failed** - Failed governance
- **Communication Before Phones** - Pre-telephone messaging
- **Measurement Systems** - Historical units of measure
- **Time Zones & Calendars** - Time standardization
- **Maritime Law & Piracy** - Naval history
- **Postal Systems** - Mail delivery history
- **Transportation History** - Evolution of travel
- **Food History** - Culinary history
- **Fashion Laws** - Historical dress codes
- **Architecture Failures** - Building disasters

---

## 🗃️ Database Schema

### Facts Table Columns

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `text` | TEXT | The fact text (required) |
| `category` | TEXT | Main category |
| `subcategory` | TEXT | Rabbit-hole subcategory |
| `era` | TEXT | Ancient / Medieval / Early Modern / Industrial / Modern |
| `region` | TEXT | Europe / Asia / Africa / Americas / Middle East / Global |
| `novelty_score` | INTEGER | 1-100 (filter >= 70) |
| `difficulty` | INTEGER | 1-5 (1=Easy, 5=Expert) |
| `text_hash` | TEXT | SHA256 hash for de-duplication (UNIQUE) |
| `is_active` | BOOLEAN | Whether fact is active |
| `review_status` | TEXT | pending / approved / rejected |
| `tags` | TEXT[] | Array of tags |
| `author` | TEXT | Author name (optional) |
| `source` | TEXT | Source URL or name (optional) |
| `created_at` | TIMESTAMPTZ | Creation timestamp |

---

## 🛡️ De-duplication System

### How It Works
1. **Normalize text**: Lowercase, trim, remove extra spaces
2. **Generate SHA256 hash**: Create unique hash of normalized text
3. **Store in `text_hash` column**: Unique index prevents duplicates
4. **Auto-generate on insert**: Database trigger handles this automatically

### Example
```sql
-- These would be detected as duplicates:
"In the 1700s, Britain lost a fleet due to a fake island on maps."
"in the 1700s britain lost a fleet due to a fake island on maps"
"In the 1700s, Britain lost a fleet due to a fake island on maps. "
```

---

## 🧪 Novelty Scoring System

### Scoring Rules (1-100)

**Positive Indicators (+points):**
- Contains specific date: +15
- Contains specific place: +10
- Contains mechanism/system: +15
- Contains named policy: +10
- Bureaucratic content: +10
- Economic content: +8
- Logistical content: +8
- Technological content: +7

**Negative Indicators (-points):**
- Overused trivia: -30
- Too famous: -25
- Obvious statement: -20
- Too generic: -15
- Lacks specificity: -10

### Filter Threshold
- **Only keep facts with novelty_score >= 70**
- Facts below 70 are rejected as "too boring"

---

## 🏭 Fact Production Pipeline

### Step 1: Generate in Micro-Themes
Instead of: "Give me history facts"

Do: "Give me 50 facts about failed 19th-century engineering projects"

### Step 2: Enforce "Not Boring" Rules
Every fact must:
- Contain at least one: specific date, place, mechanism, or named system
- Avoid: "first", "largest", "most famous" unless it's obscure
- Be: 1-2 sentences, self-contained, surprising

### Step 3: Novelty Filter
Run AI pass that scores: "How likely is this to be already known?"

Keep only: `novelty_score >= 70`

### Step 4: Import into Supabase
- Use CSV import or script
- Database auto-generates `text_hash` for de-duplication
- Set `is_active = true` and `review_status = 'approved'`

---

## 🤖 AI Prompt Template

```
Generate 50 highly specific, obscure, historically accurate facts in the category: [SUBCATEGORY].

Rules:
- Each fact must be 1-2 sentences
- Each must include a specific detail (place, system, date, mechanism, or named policy)
- Avoid famous, overused trivia
- Prefer bureaucratic, economic, technological, or logistical history
- Facts should feel like "rabbit hole" discoveries, not textbook summaries
- Do not include citations
- Do not include obvious facts
- Make them surprising but plausible

Then run:
For each fact, score its novelty from 1-100 and remove any below 70.
```

---

## ✅ Example Facts (Target Tone)

1. "In the 1700s, Britain once lost an entire fleet not to battle, but because its maps placed an island that didn't exist exactly where the fleet tried to stop."

2. "For centuries, Chinese officials used standardized bronze measuring vessels because private rulers kept secretly shrinking their units to collect more tax."

3. "In medieval Europe, some towns chained their city gates shut at night not for defense, but to prevent people from secretly moving to avoid taxes."

4. "The Roman postal system was so efficient that some messages traveled faster than European mail did 1,500 years later."

5. "In the 1800s, entire railroads were built using incompatible track widths because each company wanted to prevent competitors from using their lines."

---

## 📊 Quality Metrics

### Target Stats
- **Novelty Score**: Average >= 75
- **Difficulty Distribution**: Mix of 1-5
- **Era Distribution**: Balanced across all eras
- **Region Distribution**: Global coverage
- **Category Distribution**: All categories represented

### Success Indicators
- Users spend 5+ minutes browsing facts
- High "like" rate on facts
- Users explore multiple facts in same category
- Low "skip" rate

---

## 🚀 Scaling to 10k-100k Facts

### Phase 1: 1,000 Facts
- Cover all 40+ categories
- 20-30 facts per category
- Focus on highest novelty scores

### Phase 2: 10,000 Facts
- Deep dive into popular categories
- Add subcategories
- Expand era/region coverage

### Phase 3: 100,000 Facts
- Full rabbit-hole depth
- Multiple facts per subcategory
- Advanced filtering and recommendations

---

## 🔍 Query Examples

### Get High-Quality Facts
```sql
SELECT * FROM facts 
WHERE is_active = true 
  AND novelty_score >= 70 
ORDER BY novelty_score DESC 
LIMIT 100;
```

### Get Facts by Category
```sql
SELECT * FROM facts 
WHERE category = 'Bureaucracy Gone Wrong' 
  AND is_active = true 
  AND novelty_score >= 70;
```

### Get Facts by Era and Region
```sql
SELECT * FROM facts 
WHERE era = 'Medieval' 
  AND region = 'Europe' 
  AND is_active = true;
```

### Check for Duplicates
```sql
SELECT text_hash, COUNT(*) 
FROM facts 
GROUP BY text_hash 
HAVING COUNT(*) > 1;
```

