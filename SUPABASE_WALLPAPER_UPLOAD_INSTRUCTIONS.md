# Supabase Wallpaper Upload Instructions

## Overview
This document explains how to upload wallpaper images to Supabase Storage and set up the wallpaper catalog.

## Prerequisites
1. Supabase project set up
2. Migrations run (wallpaper_storage_setup.sql and wallpaper_catalog_table.sql)
3. Wallpaper image files ready for upload

## Step 1: Upload Images to Supabase Storage

### Via Supabase Dashboard:
1. Go to your Supabase project dashboard
2. Navigate to **Storage** → **Buckets**
3. Select the `wallpapers` bucket (created by migration)
4. Click **Upload file**
5. Upload each wallpaper image file

### Image Files to Upload:
- `wallpaper_orange_tiedye.jpg` (or `.png` if available)
- `wallpaper_mountain_road.jpg`
- `wallpaper_cherry_blossoms.jpg`
- `wallpaper_stormy_beach.jpg`
- `wallpaper_flower_sky.jpg`
- `wallpaper_autumn_orange.jpg`
- `wallpaper_distant_lighthouse.jpg`
- `wallpaper_lone_flower.jpg`
- `wallpaper_mountain_peak.jpg`
- `wallpaper_tree_night_sky.jpg`
- `wallpaper_simple_landscape.png`
- `wallpaper_dim_lightbulbs.jpg`
- `wallpaper_realistic_planets.png`
- `wallpaper_orange_gradient.jpg`
- `wallpaper_purple_flow.png`
- `wallpaper_red_lines.jpg`

**Important**: The filename in Storage must exactly match the `storage_path` value in the database.

## Step 2: Populate Database Catalog

Run the migration file: `20260116000002_populate_wallpaper_catalog.sql`

This will insert all wallpaper metadata into the `wallpaper_catalog` table.

## Step 3: Verify Setup

1. Check that all images are uploaded to Storage:
   - Go to Storage → wallpapers bucket
   - Verify all 16 files are present

2. Check database entries:
   - Go to Table Editor → wallpaper_catalog
   - Verify 16 rows exist
   - Check that `storage_path` values match filenames

3. Test in app:
   - The app should now fetch wallpapers from Supabase
   - Wallpapers will be downloaded and cached on first access

## Notes

- **Image Formats**: Supported formats are JPEG, PNG, and WebP (up to 10MB each)
- **Caching**: Images are cached locally after first download for offline access
- **Fallback**: If Supabase is unavailable, the app uses bundled wallpapers as fallback
- **Dynamic Updates**: You can add/remove wallpapers by updating the database and Storage without app updates

## Troubleshooting

- **404 errors**: Verify `storage_path` in database matches actual filename in Storage
- **Images not loading**: Check Storage bucket policies (should be public read)
- **Slow loading**: First-time downloads cache images for faster subsequent loads
