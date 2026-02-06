-- Allow anonymous uploads to wallpapers bucket
-- This is needed for scripts to upload wallpaper assets

-- Drop existing policy if it exists
DROP POLICY IF EXISTS "Anonymous uploads for wallpapers" ON storage.objects;

-- Create policy for anonymous uploads
CREATE POLICY "Anonymous uploads for wallpapers"
ON storage.objects FOR INSERT
WITH CHECK (
    bucket_id = 'wallpapers'
);
