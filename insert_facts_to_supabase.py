#!/usr/bin/env python3
"""
Insert facts directly into Supabase using REST API
"""

import json
import sys
import requests

# Supabase configuration
SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

def parse_fact_line(line):
    """Parse a pipe-separated fact line"""
    line = line.strip()
    if not line:
        return None
    
    parts = [p.strip() for p in line.split('|')]
    
    if len(parts) < 2:
        return None
    
    fact_data = {
        'text': parts[0],
        'category': parts[1],
        'is_active': True,
        'review_status': 'approved',
        'novelty_score': int(parts[6]) if len(parts) > 6 and parts[6].strip().isdigit() else 75,
        'rarity_base': 50,
        'rarity_current': 50
    }
    
    # Add optional fields
    if len(parts) > 2 and parts[2]:
        fact_data['subcategory'] = parts[2]
    
    if len(parts) > 3 and parts[3]:
        fact_data['era'] = parts[3]
    
    if len(parts) > 4 and parts[4]:
        fact_data['region'] = parts[4]
    
    if len(parts) > 5 and parts[5]:
        tags = [tag.strip() for tag in parts[5].split(',') if tag.strip()]
        if tags:
            fact_data['tags'] = tags
    
    return fact_data

def insert_facts(facts):
    """Insert facts into Supabase"""
    url = f"{SUPABASE_URL}/rest/v1/facts"
    headers = {
        "apikey": SUPABASE_ANON_KEY,
        "Authorization": f"Bearer {SUPABASE_ANON_KEY}",
        "Content-Type": "application/json",
        "Prefer": "return=minimal"
    }
    
    # Insert in batches to avoid overwhelming the API
    batch_size = 10
    total_inserted = 0
    errors = []
    
    for i in range(0, len(facts), batch_size):
        batch = facts[i:i + batch_size]
        
        try:
            response = requests.post(
                url,
                headers=headers,
                json=batch,
                timeout=30
            )
            
            if response.status_code in [200, 201]:
                total_inserted += len(batch)
                print(f"✓ Inserted batch {i//batch_size + 1} ({len(batch)} facts)")
            else:
                error_msg = f"Error inserting batch {i//batch_size + 1}: {response.status_code} - {response.text}"
                print(f"✗ {error_msg}")
                errors.append(error_msg)
                
        except Exception as e:
            error_msg = f"Exception inserting batch {i//batch_size + 1}: {str(e)}"
            print(f"✗ {error_msg}")
            errors.append(error_msg)
    
    return total_inserted, errors

def main():
    filename = "GoatApp/facts.txt"
    
    try:
        with open(filename, 'r', encoding='utf-8') as f:
            lines = f.readlines()
    except FileNotFoundError:
        print(f"Error: File '{filename}' not found")
        sys.exit(1)
    
    # Parse facts
    facts = []
    for i, line in enumerate(lines, 1):
        fact = parse_fact_line(line)
        if fact:
            facts.append(fact)
        elif line.strip():
            print(f"Warning: Skipping line {i}: {line.strip()}")
    
    if not facts:
        print("Error: No valid facts found")
        sys.exit(1)
    
    # Create duplicate facts: one with original category, one with "General"
    facts_with_duplicates = []
    for fact in facts:
        # Add fact with original category
        facts_with_duplicates.append(fact)
        
        # Add duplicate with "General" category (unless it's already General)
        if fact['category'] != 'General':
            general_fact = fact.copy()
            general_fact['category'] = 'General'
            facts_with_duplicates.append(general_fact)
    
    print(f"Found {len(facts)} original facts...")
    print(f"Creating {len(facts_with_duplicates)} total facts (including General duplicates)...")
    print(f"Connecting to Supabase: {SUPABASE_URL}")
    print()
    
    # Insert facts
    total_inserted, errors = insert_facts(facts_with_duplicates)
    
    print()
    print("=" * 50)
    print(f"Insertion complete!")
    print(f"Successfully inserted: {total_inserted}/{len(facts_with_duplicates)} facts")
    print(f"  - {len(facts)} original facts")
    print(f"  - {len(facts_with_duplicates) - len(facts)} General duplicates")
    
    if errors:
        print(f"\nErrors encountered: {len(errors)}")
        for error in errors:
            print(f"  - {error}")
    else:
        print("All facts inserted successfully! ✓")

if __name__ == '__main__':
    main()
