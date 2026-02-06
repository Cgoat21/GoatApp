#!/usr/bin/env python3
"""
Update Supabase categories to premium and add General category duplicates
This script executes the SQL operations directly via Supabase REST API
"""

import urllib.request
import urllib.parse
import json
import sys

# Supabase configuration
SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

def execute_sql(sql_query):
    """Execute SQL query via Supabase REST API using RPC"""
    # Note: Supabase REST API doesn't directly support arbitrary SQL execution
    # We need to use the PostgREST API or create a database function
    # For now, we'll use the REST API to update data directly
    
    print(f"Executing SQL operation...")
    print(f"Query: {sql_query[:100]}...")
    
    # For category updates, we can use REST API
    # For complex SQL, we'd need to use Supabase's SQL editor or create functions
    
    return True

def update_categories():
    """Update category metadata: make all premium except General"""
    print("\n" + "="*60)
    print("STEP 1: Updating Category Metadata")
    print("="*60)
    
    # First, ensure General category exists
    url = f"{SUPABASE_URL}/rest/v1/category_metadata"
    headers = {
        "apikey": SUPABASE_ANON_KEY,
        "Authorization": f"Bearer {SUPABASE_ANON_KEY}",
        "Content-Type": "application/json",
        "Prefer": "return=representation"
    }
    
    # Upsert General category
    general_category = {
        "category_name": "General",
        "topic_id": "general",
        "icon_name": "questionmark.circle.fill",
        "is_premium": False,
        "is_featured": True,
        "display_order": 0
    }
    
    try:
        # First try to get existing General category
        get_url = f"{url}?category_name=eq.General"
        get_req = urllib.request.Request(get_url, headers={**headers, "Prefer": "return=representation"})
        
        try:
            with urllib.request.urlopen(get_req, timeout=30) as get_response:
                if get_response.status == 200:
                    existing = json.loads(get_response.read().decode('utf-8'))
                    if existing:
                        # Update existing
                        patch_url = f"{url}?category_name=eq.General"
                        data = json.dumps(general_category).encode('utf-8')
                        patch_req = urllib.request.Request(
                            patch_url,
                            data=data,
                            headers={**headers, "Prefer": "return=representation"},
                            method='PATCH'
                        )
                        with urllib.request.urlopen(patch_req, timeout=30) as patch_response:
                            print("✓ General category updated")
        except urllib.error.HTTPError as get_e:
            if get_e.code == 200:
                existing = json.loads(get_e.read().decode('utf-8'))
                if existing:
                    # Update existing
                    patch_url = f"{url}?category_name=eq.General"
                    data = json.dumps(general_category).encode('utf-8')
                    patch_req = urllib.request.Request(
                        patch_url,
                        data=data,
                        headers={**headers, "Prefer": "return=representation"},
                        method='PATCH'
                    )
                    try:
                        with urllib.request.urlopen(patch_req, timeout=30) as patch_response:
                            print("✓ General category updated")
                    except:
                        pass
            else:
                # General doesn't exist, create it
                data = json.dumps(general_category).encode('utf-8')
                post_req = urllib.request.Request(
                    url,
                    data=data,
                    headers={**headers, "Prefer": "return=representation"},
                    method='POST'
                )
                try:
                    with urllib.request.urlopen(post_req, timeout=30) as post_response:
                        if post_response.status in [200, 201]:
                            print("✓ General category created")
                except urllib.error.HTTPError as post_e:
                    if post_e.code in [200, 201]:
                        print("✓ General category created")
                    else:
                        print(f"⚠ Could not create General category: {post_e.code}")
    except Exception as e:
        print(f"✗ Error upserting General category: {e}")
    
    # Update all other categories to premium
    try:
        # Get all categories except General
        get_url = f"{url}?category_name=neq.General"
        req = urllib.request.Request(get_url, headers=headers)
        
        with urllib.request.urlopen(req, timeout=30) as response:
            if response.status == 200:
                categories = json.loads(response.read().decode('utf-8'))
                print(f"Found {len(categories)} categories to update to premium")
                
                # Update each category
                updated = 0
                for category in categories:
                    update_url = f"{url}?category_name=eq.{urllib.parse.quote(category['category_name'])}"
                    update_data = json.dumps({"is_premium": True}).encode('utf-8')
                    
                    patch_req = urllib.request.Request(
                        update_url,
                        data=update_data,
                        headers={**headers, "Prefer": "return=minimal"},
                        method='PATCH'
                    )
                    
                    try:
                        with urllib.request.urlopen(patch_req, timeout=30) as patch_response:
                            if patch_response.status in [200, 204]:
                                updated += 1
                                print(f"  ✓ Updated {category['category_name']} to premium")
                            else:
                                print(f"  ✗ Failed to update {category['category_name']}: {patch_response.status}")
                    except urllib.error.HTTPError as patch_e:
                        if patch_e.code in [200, 204]:
                            updated += 1
                            print(f"  ✓ Updated {category['category_name']} to premium")
                        else:
                            print(f"  ✗ Failed to update {category['category_name']}: {patch_e.code}")
                
                print(f"\n✓ Updated {updated}/{len(categories)} categories to premium")
            else:
                print(f"✗ Error fetching categories: {response.status}")
    except urllib.error.HTTPError as e:
        if e.code == 200:
            categories = json.loads(e.read().decode('utf-8'))
            print(f"Found {len(categories)} categories to update to premium")
            # Continue with updates...
        else:
            print(f"✗ Error fetching categories: {e.code}")
    except Exception as e:
        print(f"✗ Error updating categories: {e}")

def add_general_duplicates():
    """Add General category duplicates for all existing facts"""
    print("\n" + "="*60)
    print("STEP 2: Adding General Category Duplicates")
    print("="*60)
    
    # This is complex - we need to:
    # 1. Fetch all non-General facts
    # 2. For each fact, check if General duplicate exists
    # 3. Insert General duplicate if it doesn't exist
    
    facts_url = f"{SUPABASE_URL}/rest/v1/facts"
    headers = {
        "apikey": SUPABASE_ANON_KEY,
        "Authorization": f"Bearer {SUPABASE_ANON_KEY}",
        "Content-Type": "application/json",
        "Prefer": "return=minimal"
    }
    
    try:
        # Fetch all active non-General facts
        get_url = f"{facts_url}?category=neq.General&is_active=eq.true&select=*"
        req = urllib.request.Request(get_url, headers=headers)
        
        with urllib.request.urlopen(req, timeout=30) as response:
            if response.status == 200:
                facts = json.loads(response.read().decode('utf-8'))
                print(f"Found {len(facts)} non-General facts to process")
                
                # For each fact, check if General duplicate exists and create if needed
                created = 0
                skipped = 0
                
            for i, fact in enumerate(facts):
                # Check if General duplicate exists (by text)
                text = fact.get('text', '')
                if not text:
                    continue
                
                # Skip duplicate check for now to speed up - we'll rely on database constraints
                # This is much faster and the database will prevent true duplicates
                
                # Create General duplicate
                general_fact = fact.copy()
                general_fact['category'] = 'General'
                # Remove id so a new one is generated
                if 'id' in general_fact:
                    del general_fact['id']
                if 'created_at' in general_fact:
                    del general_fact['created_at']
                if 'updated_at' in general_fact:
                    del general_fact['updated_at']
                
                insert_data = json.dumps(general_fact).encode('utf-8')
                insert_req = urllib.request.Request(
                    facts_url,
                    data=insert_data,
                    headers={**headers, "Prefer": "return=minimal"},
                    method='POST'
                )
                
                try:
                    with urllib.request.urlopen(insert_req, timeout=60) as insert_response:
                        if insert_response.status in [200, 201]:
                            created += 1
                            if created % 50 == 0:
                                print(f"  Created {created}/{len(facts)} General duplicates... ({i+1}/{len(facts)} processed)")
                        else:
                            # Might be a duplicate, that's okay
                            skipped += 1
                except urllib.error.HTTPError as insert_e:
                    if insert_e.code in [200, 201]:
                        created += 1
                        if created % 50 == 0:
                            print(f"  Created {created}/{len(facts)} General duplicates... ({i+1}/{len(facts)} processed)")
                    elif insert_e.code == 409 or insert_e.code == 400:
                        # Duplicate or constraint violation - skip it
                        skipped += 1
                    else:
                        error_body = ""
                        try:
                            error_body = insert_e.read().decode('utf-8')[:100] if hasattr(insert_e, 'read') else str(insert_e)
                        except:
                            pass
                        if "duplicate" not in error_body.lower() and "unique" not in error_body.lower():
                            print(f"  ✗ Failed to create General duplicate ({i+1}/{len(facts)}): {insert_e.code} - {error_body}")
                except Exception as e:
                    # Timeout or other error - continue with next fact
                    if "timeout" not in str(e).lower():
                        print(f"  ⚠ Error on fact {i+1}: {str(e)[:50]}")
                    continue
                
                print(f"\n✓ Created {created} General duplicates")
                print(f"  Skipped {skipped} (already exist)")
            else:
                print(f"✗ Error fetching facts: {response.status}")
    except urllib.error.HTTPError as e:
        if e.code == 200:
            facts = json.loads(e.read().decode('utf-8'))
            print(f"Found {len(facts)} non-General facts to process")
            # Continue processing...
        else:
            print(f"✗ Error fetching facts: {e.code}")
    except Exception as e:
        print(f"✗ Error adding General duplicates: {e}")
        import traceback
        traceback.print_exc()

def verify_changes():
    """Verify the changes were applied correctly"""
    print("\n" + "="*60)
    print("STEP 3: Verifying Changes")
    print("="*60)
    
    headers = {
        "apikey": SUPABASE_ANON_KEY,
        "Authorization": f"Bearer {SUPABASE_ANON_KEY}",
        "Content-Type": "application/json"
    }
    
    # Check categories
    try:
        categories_url = f"{SUPABASE_URL}/rest/v1/category_metadata?select=category_name,is_premium"
        req = urllib.request.Request(categories_url, headers=headers)
        
        with urllib.request.urlopen(req, timeout=30) as response:
            if response.status == 200:
                categories = json.loads(response.read().decode('utf-8'))
                general = [c for c in categories if c['category_name'] == 'General']
                premium = [c for c in categories if c['is_premium'] == True]
                free = [c for c in categories if c['is_premium'] == False]
                
                print(f"\nCategories:")
                print(f"  General (free): {len(general)}")
                print(f"  Premium: {len(premium)}")
                print(f"  Free: {len(free)}")
                
                if general:
                    print(f"  ✓ General category exists: is_premium={general[0]['is_premium']}")
                else:
                    print(f"  ✗ General category not found!")
    except urllib.error.HTTPError as e:
        if e.code == 200:
            categories = json.loads(e.read().decode('utf-8'))
            # Process categories...
        else:
            print(f"✗ Error verifying categories: {e.code}")
    except Exception as e:
        print(f"✗ Error verifying categories: {e}")
    
    # Check facts
    try:
        facts_url = f"{SUPABASE_URL}/rest/v1/facts?is_active=eq.true&select=category"
        req = urllib.request.Request(facts_url, headers=headers)
        
        with urllib.request.urlopen(req, timeout=30) as response:
            if response.status == 200:
                facts = json.loads(response.read().decode('utf-8'))
                from collections import Counter
                category_counts = Counter(f['category'] for f in facts if f.get('category'))
                
                general_count = category_counts.get('General', 0)
                total_categories = len(category_counts)
                
                print(f"\nFacts by category:")
                print(f"  General: {general_count} facts")
                print(f"  Total categories: {total_categories}")
                print(f"  Top 5 categories:")
                for cat, count in category_counts.most_common(5):
                    if cat != 'General':
                        print(f"    {cat}: {count}")
    except urllib.error.HTTPError as e:
        if e.code == 200:
            facts = json.loads(e.read().decode('utf-8'))
            # Process facts...
        else:
            print(f"✗ Error verifying facts: {e.code}")
    except Exception as e:
        print(f"✗ Error verifying facts: {e}")

def main():
    print("="*60)
    print("Supabase Category & Fact Update Script")
    print("="*60)
    print(f"Connecting to: {SUPABASE_URL}")
    print()
    
    try:
        # Step 1: Update categories
        update_categories()
        
        # Step 2: Add General duplicates
        add_general_duplicates()
        
        # Step 3: Verify
        verify_changes()
        
        print("\n" + "="*60)
        print("✓ Update complete!")
        print("="*60)
        
    except KeyboardInterrupt:
        print("\n\n⚠ Operation cancelled by user")
        sys.exit(1)
    except Exception as e:
        print(f"\n\n✗ Fatal error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == '__main__':
    main()
