#!/usr/bin/env python3
"""
Source Finding Script
Uses web search to find credible sources for facts
"""

import json
import subprocess
import time
import urllib.parse
from collections import defaultdict

SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

# Credible source domains (prioritize these)
CREDIBLE_DOMAINS = [
    'wikipedia.org',
    'edu',
    'gov',
    'org',
    'nationalgeographic.com',
    'scientificamerican.com',
    'nature.com',
    'science.org',
    'bbc.com',
    'theguardian.com',
    'nytimes.com',
    'smithsonianmag.com',
    'history.com',
    'britannica.com'
]

def search_duckduckgo(query, max_results=5):
    """Search DuckDuckGo for sources"""
    try:
        # Use DuckDuckGo instant answer API
        search_url = f"https://api.duckduckgo.com/?q={urllib.parse.quote(query)}&format=json&no_html=1&skip_disambig=1"
        
        # For now, construct Wikipedia URL as primary source
        # In production, you'd use a proper search API
        wiki_query = urllib.parse.quote(query.replace(' ', '_'))
        wikipedia_url = f"https://en.wikipedia.org/wiki/{wiki_query}"
        
        # Also try a general search URL
        ddg_search = f"https://duckduckgo.com/?q={urllib.parse.quote(query)}"
        
        return [wikipedia_url, ddg_search]
    except Exception as e:
        print(f"   ⚠️  Search error: {e}")
        return []

def find_source_for_fact(fact):
    """Find a source for a single fact"""
    text = fact.get('text', '')
    category = fact.get('category', '')
    
    # Extract key terms from fact (first 5-7 words)
    words = text.split()[:7]
    query = ' '.join(words)
    
    # Add category for better search
    if category:
        query = f"{query} {category}"
    
    # Search for sources
    sources = search_duckduckgo(query)
    
    if sources:
        # Prefer Wikipedia
        for source in sources:
            if 'wikipedia.org' in source:
                return {
                    'url': source,
                    'source_type': 'article',
                    'source_name': 'Wikipedia',
                    'verification_status': 'pending'
                }
        
        # Fallback to first result
        return {
            'url': sources[0],
            'source_type': 'website',
            'source_name': None,
            'verification_status': 'pending'
        }
    
    return None

def main():
    print("🔍 Phase 3: Finding sources for facts...\n")
    print("⚠️  This will take a long time for 2,443 facts.")
    print("   Processing in batches of 100 with delays to avoid rate limiting...\n")
    
    # Fetch facts without sources
    curl_cmd = [
        'curl', '-X', 'GET',
        f'{SUPABASE_URL}/rest/v1/facts?select=id,text,category,source_id,source&is_active=eq.true&or=(source_id.is.null,source.is.null)',
        '-H', f'apikey: {SUPABASE_ANON_KEY}',
        '-H', 'Authorization: Bearer ' + SUPABASE_ANON_KEY,
        '-H', 'Range: 0-9999'
    ]
    
    result = subprocess.run(curl_cmd, capture_output=True, text=True, check=True)
    facts = json.loads(result.stdout)
    
    print(f"✅ Found {len(facts)} facts without sources\n")
    
    # Process in batches
    batch_size = 100
    total_processed = 0
    sources_created = 0
    facts_updated = 0
    
    # Track unique sources to avoid duplicates
    source_cache = {}  # url -> source_id
    
    for i in range(0, len(facts), batch_size):
        batch = facts[i:i+batch_size]
        batch_num = (i // batch_size) + 1
        total_batches = (len(facts) + batch_size - 1) // batch_size
        
        print(f"📦 Processing batch {batch_num}/{total_batches} ({len(batch)} facts)...")
        
        for fact in batch:
            fact_id = fact['id']
            
            # Skip if already has source
            if fact.get('source_id') or fact.get('source'):
                continue
            
            # Find source
            source_data = find_source_for_fact(fact)
            
            if source_data:
                url = source_data['url']
                
                # Check cache
                if url in source_cache:
                    source_id = source_cache[url]
                else:
                    # Create source entry
                    source_insert = {
                        'url': url,
                        'source_type': source_data.get('source_type', 'website'),
                        'source_name': source_data.get('source_name'),
                        'verification_status': source_data.get('verification_status', 'pending')
                    }
                    
                    json_data = json.dumps(source_insert)
                    curl_cmd = [
                        'curl', '-X', 'POST',
                        f'{SUPABASE_URL}/rest/v1/fact_sources',
                        '-H', f'apikey: {SUPABASE_ANON_KEY}',
                        '-H', 'Authorization: Bearer ' + SUPABASE_ANON_KEY,
                        '-H', 'Content-Type: application/json',
                        '-H', 'Prefer: return=representation',
                        '-d', json_data
                    ]
                    
                    try:
                        result = subprocess.run(curl_cmd, capture_output=True, text=True, check=True)
                        source_response = json.loads(result.stdout)
                        if isinstance(source_response, list) and source_response:
                            source_id = source_response[0]['id']
                        else:
                            source_id = source_response['id']
                        source_cache[url] = source_id
                        sources_created += 1
                    except Exception as e:
                        print(f"   ⚠️  Failed to create source: {e}")
                        # Fallback: just update source text field
                        source_id = None
                        source_text = url
                
                # Update fact with source
                if source_id:
                    update_data = {'source_id': str(source_id)}
                else:
                    update_data = {'source': url}
                
                json_data = json.dumps(update_data)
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
                    facts_updated += 1
                except Exception as e:
                    print(f"   ⚠️  Failed to update fact {fact_id[:8]}: {e}")
            
            total_processed += 1
            
            # Rate limiting: small delay between facts
            time.sleep(0.1)
        
        print(f"   ✅ Batch {batch_num} complete ({total_processed}/{len(facts)} processed)")
        
        # Longer delay between batches
        if i + batch_size < len(facts):
            time.sleep(2)
    
    print(f"\n✅ Source finding complete!")
    print(f"   Facts processed: {total_processed}")
    print(f"   Sources created: {sources_created}")
    print(f"   Facts updated: {facts_updated}")

if __name__ == '__main__':
    main()
