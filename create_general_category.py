#!/usr/bin/env python3
"""
Create General category directly
"""

import urllib.request
import json

SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

url = f"{SUPABASE_URL}/rest/v1/category_metadata"
headers = {
    "apikey": SUPABASE_ANON_KEY,
    "Authorization": f"Bearer {SUPABASE_ANON_KEY}",
    "Content-Type": "application/json",
    "Prefer": "return=representation"
}

general_category = {
    "category_name": "General",
    "topic_id": "general",
    "icon_name": "questionmark.circle.fill",
    "is_premium": False,
    "is_featured": True,
    "display_order": 0
}

print("Creating General category...")
data = json.dumps(general_category).encode('utf-8')
req = urllib.request.Request(url, data=data, headers=headers, method='POST')

try:
    with urllib.request.urlopen(req, timeout=30) as response:
        result = json.loads(response.read().decode('utf-8'))
        print(f"✓ Success! Created: {result}")
except urllib.error.HTTPError as e:
    if e.code in [200, 201]:
        result = json.loads(e.read().decode('utf-8'))
        print(f"✓ Success! Created: {result}")
    else:
        error_body = e.read().decode('utf-8')
        print(f"✗ Error {e.code}: {error_body}")
        # Try PATCH if it already exists
        if e.code == 409 or "duplicate" in error_body.lower() or "unique" in error_body.lower():
            print("\nTrying to update existing General category...")
            patch_url = f"{url}?category_name=eq.General"
            patch_req = urllib.request.Request(patch_url, data=data, headers=headers, method='PATCH')
            try:
                with urllib.request.urlopen(patch_req, timeout=30) as patch_response:
                    print("✓ Updated existing General category")
            except urllib.error.HTTPError as patch_e:
                if patch_e.code in [200, 204]:
                    print("✓ Updated existing General category")
                else:
                    print(f"✗ Patch failed: {patch_e.code} - {patch_e.read().decode('utf-8')}")
except Exception as e:
    print(f"✗ Exception: {e}")
