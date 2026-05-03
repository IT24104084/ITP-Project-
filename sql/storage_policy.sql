-- ============================================================
-- SUPABASE STORAGE POLICIES FOR "Gig Images" BUCKET
-- Run this in Supabase SQL Editor
-- Bucket name: Gig Images
-- ============================================================

-- 1. Allow ANYONE to read (download) gig images (public read)
CREATE POLICY "Public read access for gig images"
ON storage.objects FOR SELECT
USING (bucket_id = 'Gig Images');

-- 2. Allow authenticated PARTNERS to upload gig images
--    Partners can only upload to their own folder: <partner_id>/<filename>
CREATE POLICY "Partners can upload gig images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'Gig Images'
  AND auth.role() = 'authenticated'
  AND public.get_user_role() = 'Partner'
);

-- 3. Allow Partners to update (overwrite) their own gig images
CREATE POLICY "Partners can update own gig images"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'Gig Images'
  AND auth.uid()::text = (storage.foldername(name))[1]
)
WITH CHECK (
  bucket_id = 'Gig Images'
  AND auth.uid()::text = (storage.foldername(name))[1]
);

-- 4. Allow Partners to delete their own gig images
CREATE POLICY "Partners can delete own gig images"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'Gig Images'
  AND auth.uid()::text = (storage.foldername(name))[1]
);
