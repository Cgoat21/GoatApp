#!/usr/bin/env python3
"""
Final fix for categories - ensure General exists and all others are premium
"""

import urllib.request
import urllib.parse
import json

SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

headers = {
    "apikey": SUPABASE_ANON_KEY,
    "Authorization": f"Bearer {SUPABASE_ANON_KEY}",
    "Content-Type": "application/json",
    "Prefer": "return=representation"
}

print("="*60)
print("Fixing Category Metadata")
print("="*60)

url = f"{SUPABASE_URL}/rest/v1/category_metadata"

# Step 1: Create/Update General category
print("\n1. Creating/Updating General category...")
general_category = {
    "category_name": "General",
    "topic_id": "general",
    "icon_name": "questionmark.circle.fill",
    "is_premium": False,
    "is_featured": True,
    "display_order": 0
}

try:
    # Try to get existing
    get_url = f"{url}?category_name=eq.General"
    get_req = urllib.request.Request(get_url, headers={**headers, "Prefer": "return=representation"})
    try:
        with urllib.request.urlopen(get_req, timeout=30) as get_response:
            existing = json.loads(get_response.read().decode('utf-8'))
            if existing:
                # Update
                patch_url = f"{url}?category_name=eq.General"
                data = json.dumps(general_category).encode('utf-8')
                patch_req = urllib.request.Request(patch_url, data=data, headers=headers, method='PATCH')
                with urllib.request.urlopen(patch_req, timeout=30) as patch_response:
                    print("  ✓ General category updated")
    except urllib.error.HTTPError as get_e:
        if get_e.code == 200:
            existing = json.loads(get_e.read().decode('utf-8'))
            if existing:
                patch_url = f"{url}?category_name=eq.General"
                data = json.dumps(general_category).encode('utf-8')
                patch_req = urllib.request.Request(patch_url, data=data, headers=headers, method='PATCH')
                try:
                    with urllib.request.urlopen(patch_req, timeout=30):
                        print("  ✓ General category updated")
                except:
                    pass
        else:
            # Create new
            data = json.dumps(general_category).encode('utf-8')
            post_req = urllib.request.Request(url, data=data, headers=headers, method='POST')
            try:
                with urllib.request.urlopen(post_req, timeout=30) as post_response:
                    print("  ✓ General category created")
            except urllib.error.HTTPError as post_e:
                if post_e.code in [200, 201]:
                    print("  ✓ General category created")
                else:
                    print(f"  ✗ Error creating General: {post_e.code}")
except Exception as e:
    print(f"  ✗ Error: {e}")

# Step 2: Update all other categories to premium
print("\n2. Updating all other categories to premium...")
try:
    get_url = f"{url}?category_name=neq.General&select=category_name"
    get_req = urllib.request.Request(get_url, headers={**headers, "Prefer": "return=representation"})
    
    with urllib.request.urlopen(get_req, timeout=30) as response:
        categories = json.loads(response.read().decode('utf-8'))
        print(f"  Found {len(categories)} categories to update")
        
        updated = 0
        for category in categories:
            cat_name = category['category_name']
            update_url = f"{url}?category_name=eq.{urllib.parse.quote(cat_name)}"
            update_data = json.dumps({"is_premium": True}).encode('utf-8')
            patch_req = urllib.request.Request(update_url, data=update_data, headers={**headers, "Prefer": "return=minimal"}, method='PATCH')
            
            try:
                with urllib.request.urlopen(patch_req, timeout=30):
                    updated += 1
                    if updated % 5 == 0:
                        print(f"  Updated {updated}/{len(categories)}...")
            except urllib.error.HTTPError as patch_e:
                if patch_e.code in [200, 204]:
                    updated += 1
                else:
                    print(f"  ✗ Failed to update {cat_name}: {patch_e.code}")
        
        print(f"  ✓ Updated {updated}/{len(categories)} categories to premium")
except urllib.error.HTTPError as e:
    if e.code == 200:
        categories = json.loads(e.read().decode('utf-8'))
        # Process...
    else:
        print(f"  ✗ Error: {e.code}")
except Exception as e:
    print(f"  ✗ Error: {e}")

# Step 3: Verify
print("\n3. Verifying...")
try:
    verify_url = f"{url}?select=category_name,is_premium&order=category_name"
    verify_req = urllib.request.Request(verify_url, headers={**headers, "Prefer": "return=representation"})
    with urllib.request.urlopen(verify_req, timeout=30) as verify_response:
        all_cats = json.loads(verify_response.read().decode('utf-8'))
        general = [c for c in all_cats if c['category_name'] == 'General']
        premium = [c for c in all_cats if c.get('is_premium') == True]
        free = [c for c in all_cats if c.get('is_premium') == False]
        
        print(f"  Total categories: {len(all_cats)}")
        print(f"  General (free): {len(general)}")
        if general:
            print(f"    ✓ General: is_premium={general[0].get('is_premium')}")
        print(f"  Premium: {len(premium)}")
        print(f"  Free: {len(free)}")
        if len(free) == 1 and free[0]['category_name'] == 'General':
            print("  ✓ SUCCESS: Only General is free!")
        else:
            print(f"  ⚠ Warning: {len(free)} free categories (should be 1)")
except Exception as e:
    print(f"  ✗ Error verifying: {e}")

print("\n" + "="*60)
print("✓ Complete!")
print("="*60)
