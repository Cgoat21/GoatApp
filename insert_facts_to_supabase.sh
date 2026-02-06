#!/bin/bash

# Supabase configuration
SUPABASE_URL="https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

# Read facts and convert to JSON array
python3 << 'PYTHON_SCRIPT'
import json
import sys

def parse_fact_line(line):
    line = line.strip()
    if not line:
        return None
    
    parts = [p.strip() for p in line.split('|')]
    if len(parts) < 2:
        return None
    
    fact = {
        'text': parts[0],
        'category': parts[1],
        'is_active': True,
        'review_status': 'approved',
        'novelty_score': int(parts[6]) if len(parts) > 6 and parts[6].strip().isdigit() else 75,
        'rarity_base': 50,
        'rarity_current': 50
    }
    
    if len(parts) > 2 and parts[2]:
        fact['subcategory'] = parts[2]
    if len(parts) > 3 and parts[3]:
        fact['era'] = parts[3]
    if len(parts) > 4 and parts[4]:
        fact['region'] = parts[4]
    if len(parts) > 5 and parts[5]:
        tags = [tag.strip() for tag in parts[5].split(',') if tag.strip()]
        if tags:
            fact['tags'] = tags
    
    return fact

facts = []
with open('GoatApp/facts.txt', 'r', encoding='utf-8') as f:
    for line in f:
        fact = parse_fact_line(line)
        if fact:
            facts.append(fact)

# Output JSON
print(json.dumps(facts, ensure_ascii=False))
PYTHON_SCRIPT
