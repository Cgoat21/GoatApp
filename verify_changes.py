#!/usr/bin/env python3
"""
Quick verification script to check the current state
"""

import urllib.request
import urllib.parse
import json

SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

headers = {
    "apikey": SUPABASE_ANON_KEY,
    "Authorization": f"Bearer {SUPABASE_ANON_KEY}",
    "Content-Type": "application/json"
}

print("="*60)
print("Verifying Current State")
print("="*60)

# Check categories
print("\n📁 Categories:")
try:
    categories_url = f"{SUPABASE_URL}/rest/v1/category_metadata?select=category_name,is_premium&order=category_name"
    req = urllib.request.Request(categories_url, headers=headers)
    with urllib.request.urlopen(req, timeout=30) as response:
        categories = json.loads(response.read().decode('utf-8'))
        general = [c for c in categories if c['category_name'] == 'General']
        premium = [c for c in categories if c.get('is_premium') == True]
        free = [c for c in categories if c.get('is_premium') == False]
        
        print(f"  Total categories: {len(categories)}")
        print(f"  General (free): {len(general)}")
        if general:
            print(f"    ✓ General exists: is_premium={general[0].get('is_premium')}")
        print(f"  Premium: {len(premium)}")
        print(f"  Free (non-premium): {len(free)}")
        if free:
            print(f"    Free categories: {[c['category_name'] for c in free]}")
except Exception as e:
    print(f"  ✗ Error: {e}")

# Check facts
print("\n📝 Facts:")
try:
    facts_url = f"{SUPABASE_URL}/rest/v1/facts?is_active=eq.true&select=category"
    req = urllib.request.Request(facts_url, headers=headers)
    with urllib.request.urlopen(req, timeout=30) as response:
        facts = json.loads(response.read().decode('utf-8'))
        from collections import Counter
        category_counts = Counter(f['category'] for f in facts if f.get('category'))
        
        general_count = category_counts.get('General', 0)
        total_facts = len(facts)
        total_categories = len(category_counts)
        
        print(f"  Total active facts: {total_facts}")
        print(f"  General category: {general_count} facts")
        print(f"  Total categories with facts: {total_categories}")
        print(f"  Top 10 categories:")
        for cat, count in category_counts.most_common(10):
            marker = " (General)" if cat == 'General' else ""
            print(f"    {cat}: {count}{marker}")
except Exception as e:
    print(f"  ✗ Error: {e}")

print("\n" + "="*60)
