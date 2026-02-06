-- Create wallpapers storage bucket for wallpaper images
-- This bucket will store all wallpaper image files

-- Create the storage bucket (if it doesn't exist)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'wallpapers',
    'wallpapers',
    true, -- Public read access
    10485760, -- 10MB file size limit
    ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

-- Create storage policy for public read access
CREATE POLICY "Public read access for wallpapers"
ON storage.objects FOR SELECT
USING (bucket_id = 'wallpapers');

-- Create storage policy for authenticated uploads (admin only - adjust as needed)
CREATE POLICY "Authenticated uploads for wallpapers"
ON storage.objects FOR INSERT
WITH CHECK (
    bucket_id = 'wallpapers' AND
    auth.role() = 'authenticated'
);

-- Allow anonymous uploads for wallpapers (since these are public assets)
CREATE POLICY "Anonymous uploads for wallpapers"
ON storage.objects FOR INSERT
WITH CHECK (
    bucket_id = 'wallpapers'
);

-- Create storage policy for authenticated updates (admin only - adjust as needed)
CREATE POLICY "Authenticated updates for wallpapers"
ON storage.objects FOR UPDATE
USING (
    bucket_id = 'wallpapers' AND
    auth.role() = 'authenticated'
);

-- Create storage policy for authenticated deletes (admin only - adjust as needed)
CREATE POLICY "Authenticated deletes for wallpapers"
ON storage.objects FOR DELETE
USING (
    bucket_id = 'wallpapers' AND
    auth.role() = 'authenticated'
);
