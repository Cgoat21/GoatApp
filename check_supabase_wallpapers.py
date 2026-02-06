#!/usr/bin/env python3
"""
Check what wallpapers are currently in Supabase Storage
"""

import subprocess
import json

SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

STORAGE_URL = f"{SUPABASE_URL}/storage/v1"

def list_files_in_bucket(bucket_name="wallpapers"):
    """List all files in the wallpapers bucket"""
    print(f"Checking files in '{bucket_name}' bucket...")
    
    result = subprocess.run(
        [
            "curl", "-s", "-X", "POST",
            f"{STORAGE_URL}/object/list/{bucket_name}",
            "-H", f"apikey: {SUPABASE_ANON_KEY}",
            "-H", f"Authorization: Bearer {SUPABASE_ANON_KEY}",
            "-H", "Content-Type: application/json",
            "-d", '{"prefix": "", "limit": 100}'
        ],
        capture_output=True,
        text=True
    )
    
    if result.returncode == 0:
        try:
            files = json.loads(result.stdout)
            if isinstance(files, list):
                print(f"\n✅ Found {len(files)} files in bucket:")
                for file in files:
                    print(f"   - {file.get('name', 'Unknown')} ({file.get('metadata', {}).get('size', 0)} bytes)")
                return files
            else:
                print(f"Response: {files}")
                return []
        except json.JSONDecodeError:
            print(f"Could not parse response: {result.stdout}")
            return []
    else:
        print(f"❌ Error: {result.stderr or result.stdout}")
        return []

def check_database_catalog():
    """Check wallpaper_catalog table"""
    print("\nChecking wallpaper_catalog database table...")
    
    result = subprocess.run(
        [
            "curl", "-s", "-X", "GET",
            f"{SUPABASE_URL}/rest/v1/wallpaper_catalog?select=*",
            "-H", f"apikey: {SUPABASE_ANON_KEY}",
            "-H", f"Authorization: Bearer {SUPABASE_ANON_KEY}"
        ],
        capture_output=True,
        text=True
    )
    
    if result.returncode == 0:
        try:
            entries = json.loads(result.stdout)
            if isinstance(entries, list):
                print(f"✅ Found {len(entries)} entries in wallpaper_catalog:")
                for entry in entries:
                    print(f"   - {entry.get('name')} ({entry.get('storage_path')}) - Premium: {entry.get('is_premium')}")
                return entries
            else:
                print(f"Response: {entries}")
                return []
        except json.JSONDecodeError:
            if "relation" in result.stdout.lower() and "does not exist" in result.stdout.lower():
                print("❌ wallpaper_catalog table does not exist. Run the migration first!")
            else:
                print(f"Could not parse response: {result.stdout}")
            return []
    else:
        print(f"❌ Error: {result.stderr or result.stdout}")
        return []

if __name__ == "__main__":
    print("=" * 60)
    print("Checking Supabase Wallpapers")
    print("=" * 60)
    print()
    
    # Check storage
    storage_files = list_files_in_bucket()
    
    # Check database
    db_entries = check_database_catalog()
    
    print()
    print("=" * 60)
    if storage_files:
        print(f"✅ Storage: {len(storage_files)} files found")
    else:
        print("⚠️  Storage: No files found")
    
    if db_entries:
        print(f"✅ Database: {len(db_entries)} entries found")
    else:
        print("⚠️  Database: No entries found (run migration to populate)")
    print("=" * 60)
