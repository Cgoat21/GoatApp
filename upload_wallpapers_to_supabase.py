#!/usr/bin/env python3
"""
Upload wallpaper assets from local Assets folder to Supabase Storage
"""

import os
import subprocess
import json
from pathlib import Path

SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

# Storage API endpoint
STORAGE_URL = f"{SUPABASE_URL}/storage/v1"

def check_bucket_exists(bucket_name="wallpapers"):
    """Check if the wallpapers bucket exists"""
    print(f"Checking if bucket '{bucket_name}' exists...")
    
    result = subprocess.run(
        [
            "curl", "-s", "-X", "GET",
            f"{STORAGE_URL}/bucket/{bucket_name}",
            "-H", f"apikey: {SUPABASE_ANON_KEY}",
            "-H", f"Authorization: Bearer {SUPABASE_ANON_KEY}"
        ],
        capture_output=True,
        text=True
    )
    
    if result.returncode == 0:
        try:
            bucket_info = json.loads(result.stdout)
            print(f"✅ Bucket '{bucket_name}' exists")
            print(f"   Public: {bucket_info.get('public', 'N/A')}")
            return True
        except json.JSONDecodeError:
            if "404" in result.stdout or "does not exist" in result.stdout.lower():
                print(f"❌ Bucket '{bucket_name}' does not exist")
                return False
            else:
                print(f"⚠️ Error checking bucket: {result.stdout}")
                return False
    else:
        if "404" in result.stderr or "404" in result.stdout:
            print(f"❌ Bucket '{bucket_name}' does not exist")
            return False
        else:
            print(f"⚠️ Error checking bucket: {result.stderr or result.stdout}")
            return False

def upload_file_to_storage(bucket_name, file_path, storage_path):
    """Upload a file to Supabase Storage"""
    print(f"Uploading {os.path.basename(file_path)} to {storage_path}...")
    
    content_type = get_content_type(file_path)
    
    # Use curl to upload file
    result = subprocess.run(
        [
            "curl", "-s", "-X", "POST",
            f"{STORAGE_URL}/object/{bucket_name}/{storage_path}",
            "-H", f"apikey: {SUPABASE_ANON_KEY}",
            "-H", f"Authorization: Bearer {SUPABASE_ANON_KEY}",
            "-H", f"Content-Type: {content_type}",
            "-H", "x-upsert: true",
            "--data-binary", f"@{file_path}"
        ],
        capture_output=True,
        text=True
    )
    
    if result.returncode == 0 and ("200" in result.stdout or "201" in result.stdout or not result.stdout.strip()):
        print(f"   ✅ Uploaded successfully")
        return True
    else:
        print(f"   ❌ Upload failed: {result.stderr or result.stdout}")
        return False

def get_content_type(file_path):
    """Get content type based on file extension"""
    ext = os.path.splitext(file_path)[1].lower()
    content_types = {
        '.jpg': 'image/jpeg',
        '.jpeg': 'image/jpeg',
        '.png': 'image/png',
        '.webp': 'image/webp'
    }
    return content_types.get(ext, 'application/octet-stream')

def get_wallpaper_files():
    """Get all wallpaper image files from the Assets folder"""
    wallpaper_dir = Path("GoatApp/Assets.xcassets/wallpapers")
    
    if not wallpaper_dir.exists():
        print(f"❌ Wallpaper directory not found: {wallpaper_dir}")
        return []
    
    # Mapping of imageset folders to storage filenames
    # We'll use the highest resolution version (usually the base file)
    wallpaper_mapping = {
        "wallpaper_autumn_orange": "wallpaper_autumn_orange.jpg",
        "wallpaper_cherry_blossoms": "wallpaper_cherry_blossoms.jpg",
        "wallpaper_dim_lightbulbs": "wallpaper_dim_lightbulbs.jpg",
        "wallpaper_distant_lighthouse": "wallpaper_distant_lighthouse.jpg",
        "wallpaper_flower_sky": "wallpaper_flower_sky.jpg",
        "wallpaper_lone_flower": "wallpaper_lone_flower.jpg",
        "wallpaper_mountain_peak": "wallpaper_mountain_peak.jpg",
        "wallpaper_mountain_road": "wallpaper_mountain_road.jpg",
        "wallpaper_orange_gradient": "wallpaper_orange_gradient.jpg",
        "wallpaper_orange_tiedye": "wallpaper_orange_tiedye.jpg",
        "wallpaper_purple_flow": "wallpaper_purple_flow.png",
        "wallpaper_realistic_planets": "wallpaper_realistic_planets.png",
        "wallpaper_red_lines": "wallpaper_red_lines.jpg",
        "wallpaper_simple_landscape": "wallpaper_simple_landscape.png",
        "wallpaper_stormy_beach": "wallpaper_stormy_beach.jpg",
        "wallpaper_tree_night_sky": "wallpaper_tree_night_sky.jpg",
    }
    
    files_to_upload = []
    
    for imageset_name, storage_filename in wallpaper_mapping.items():
        # Handle stormy_beach folder which may have newline in name
        imageset_dir = wallpaper_dir / f"{imageset_name}.imageset"
        
        # If not found, try searching for it (handles special characters)
        if not imageset_dir.exists():
            # Try to find folder by pattern
            matching_dirs = list(wallpaper_dir.glob(f"*{imageset_name}*.imageset"))
            if matching_dirs:
                imageset_dir = matching_dirs[0]
            else:
                print(f"⚠️ Imageset not found: {imageset_name}")
                continue
        
        # Find the main image file (prefer base file without scale suffix)
        image_files = list(imageset_dir.glob("*.jpg")) + list(imageset_dir.glob("*.png"))
        
        # Prefer files without " 1" or " 2" suffix (these are @2x, @3x variants)
        main_files = [f for f in image_files if " 1" not in f.name and " 2" not in f.name]
        
        if main_files:
            source_file = main_files[0]
        elif image_files:
            source_file = image_files[0]  # Fallback to any image
        else:
            print(f"⚠️ No image file found in {imageset_name}")
            continue
        
        files_to_upload.append({
            "source": source_file,
            "storage_path": storage_filename
        })
    
    return files_to_upload

def main():
    print("=" * 60)
    print("Upload Wallpapers to Supabase Storage")
    print("=" * 60)
    print()
    
    # Check if bucket exists
    if not check_bucket_exists("wallpapers"):
        print("\n❌ Please create the 'wallpapers' bucket in Supabase first!")
        print("   You can do this via:")
        print("   1. Supabase Dashboard → Storage → New Bucket")
        print("   2. Or run the migration: 20260116000000_wallpaper_storage_setup.sql")
        return
    
    print()
    print("⚠️  NOTE: File uploads require authenticated access.")
    print("   The anon key can only read files, not upload them.")
    print("   You have two options:")
    print()
    print("   Option 1: Upload via Supabase Dashboard (Recommended)")
    print("   - Go to Supabase Dashboard → Storage → wallpapers bucket")
    print("   - Click 'Upload file' and upload each wallpaper")
    print()
    print("   Option 2: Use Service Role Key (for scripts)")
    print("   - Replace SUPABASE_ANON_KEY with SUPABASE_SERVICE_ROLE_KEY")
    print("   - Service role key has full permissions")
    print()
    print("   Attempting uploads with anon key (will likely fail due to RLS)...")
    print()
    
    # Get all wallpaper files
    print("Scanning for wallpaper files...")
    files_to_upload = get_wallpaper_files()
    
    if not files_to_upload:
        print("❌ No wallpaper files found to upload")
        return
    
    print(f"Found {len(files_to_upload)} wallpapers to upload\n")
    
    # Upload each file
    successful = 0
    failed = 0
    
    for file_info in files_to_upload:
        success = upload_file_to_storage(
            "wallpapers",
            str(file_info["source"]),
            file_info["storage_path"]
        )
        if success:
            successful += 1
        else:
            failed += 1
        print()
    
    # Summary
    print("=" * 60)
    print(f"Upload complete: {successful} successful, {failed} failed")
    print("=" * 60)
    
    if successful > 0:
        print("\n✅ Wallpapers are now in Supabase Storage!")
        print("   Remember to run the migration to populate the database:")
        print("   - 20260116000002_populate_wallpaper_catalog.sql")

if __name__ == "__main__":
    main()
