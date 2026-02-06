#!/usr/bin/env python3
"""
Database Cleanup Script
Populates missing fields and ensures data consistency
"""

import json
import subprocess
from datetime import datetime

SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

VALID_ERAS = ['Ancient', 'Medieval', 'Early Modern', 'Industrial', 'Modern', 'Contemporary']
VALID_REGIONS = ['Europe', 'Asia', 'Africa', 'Americas', 'Middle East', 'Global']

def main():
    print("🧹 Phase 5: Database Cleanup...\n")
    
    # Fetch all active facts
    curl_cmd = [
        'curl', '-X', 'GET',
        f'{SUPABASE_URL}/rest/v1/facts?select=id,text,word_count,char_count,novelty_score,review_status,era,region,updated_at&is_active=eq.true',
        '-H', f'apikey: {SUPABASE_ANON_KEY}',
        '-H', 'Authorization: Bearer ' + SUPABASE_ANON_KEY,
        '-H', 'Range: 0-9999'
    ]
    
    result = subprocess.run(curl_cmd, capture_output=True, text=True, check=True)
    facts = json.loads(result.stdout)
    
    print(f"✅ Loaded {len(facts)} active facts\n")
    
    updates_needed = []
    
    for fact in facts:
        fact_id = fact['id']
        text = fact.get('text', '')
        updates = {}
        
        # Calculate word_count and char_count if missing
        if not fact.get('word_count'):
            word_count = len(text.split())
            updates['word_count'] = word_count
        
        if not fact.get('char_count'):
            char_count = len(text)
            updates['char_count'] = char_count
        
        # Set default novelty_score if missing
        if not fact.get('novelty_score'):
            updates['novelty_score'] = 75  # Default value
        
        # Ensure review_status is 'approved' for active facts
        if fact.get('review_status') != 'approved':
            updates['review_status'] = 'approved'
        
        # Validate era
        era = fact.get('era')
        if era and era not in VALID_ERAS:
            # Try to fix common variations
            era_fixes = {
                'ancient': 'Ancient',
                'medieval': 'Medieval',
                'early modern': 'Early Modern',
                'industrial': 'Industrial',
                'modern': 'Modern',
                'contemporary': 'Contemporary'
            }
            era_lower = era.lower()
            if era_lower in era_fixes:
                updates['era'] = era_fixes[era_lower]
            else:
                updates['era'] = None  # Remove invalid era
        
        # Validate region
        region = fact.get('region')
        if region and region not in VALID_REGIONS:
            # Try to fix common variations
            region_fixes = {
                'europe': 'Europe',
                'asia': 'Asia',
                'africa': 'Africa',
                'americas': 'Americas',
                'america': 'Americas',
                'middle east': 'Middle East',
                'middleeast': 'Middle East',
                'global': 'Global',
                'worldwide': 'Global'
            }
            region_lower = region.lower()
            if region_lower in region_fixes:
                updates['region'] = region_fixes[region_lower]
            else:
                updates['region'] = None  # Remove invalid region
        
        # Set updated_at timestamp
        updates['updated_at'] = datetime.utcnow().isoformat() + 'Z'
        
        if updates:
            updates_needed.append({
                'id': fact_id,
                'updates': updates
            })
    
    print(f"📊 Found {len(updates_needed)} facts needing updates\n")
    print("📝 Applying updates in batches...\n")
    
    # Apply updates in batches
    batch_size = 50
    total_updated = 0
    
    for i in range(0, len(updates_needed), batch_size):
        batch = updates_needed[i:i+batch_size]
        batch_num = (i // batch_size) + 1
        total_batches = (len(updates_needed) + batch_size - 1) // batch_size
        
        print(f"📦 Processing batch {batch_num}/{total_batches}...")
        
        for item in batch:
            fact_id = item['id']
            updates = item['updates']
            
            json_data = json.dumps(updates)
            curl_cmd = [
                'curl', '-X', 'PATCH',
                f'{SUPABASE_URL}/rest/v1/facts?id=eq.{fact_id}',
                '-H', f'apikey: {SUPABASE_ANON_KEY}',
                '-H', 'Authorization: Bearer ' + SUPABASE_ANON_KEY,
                '-H', 'Content-Type: application/json',
                '-H', 'Prefer: return=minimal',
                '-d', json_data
            ]
            
            try:
                subprocess.run(curl_cmd, capture_output=True, text=True, check=True)
                total_updated += 1
            except subprocess.CalledProcessError as e:
                print(f"   ⚠️  Failed to update fact {fact_id[:8]}: {e.stderr}")
        
        print(f"   ✅ Batch {batch_num} complete")
    
    print(f"\n✅ Database cleanup complete!")
    print(f"   Facts updated: {total_updated}/{len(updates_needed)}")
    
    # Summary statistics
    word_count_fixed = sum(1 for item in updates_needed if 'word_count' in item['updates'])
    char_count_fixed = sum(1 for item in updates_needed if 'char_count' in item['updates'])
    novelty_fixed = sum(1 for item in updates_needed if 'novelty_score' in item['updates'])
    review_status_fixed = sum(1 for item in updates_needed if 'review_status' in item['updates'])
    era_fixed = sum(1 for item in updates_needed if 'era' in item['updates'])
    region_fixed = sum(1 for item in updates_needed if 'region' in item['updates'])
    
    print(f"\n📊 Update Summary:")
    print(f"   word_count populated: {word_count_fixed}")
    print(f"   char_count populated: {char_count_fixed}")
    print(f"   novelty_score set: {novelty_fixed}")
    print(f"   review_status fixed: {review_status_fixed}")
    print(f"   era validated: {era_fixed}")
    print(f"   region validated: {region_fixed}")

if __name__ == '__main__':
    main()
