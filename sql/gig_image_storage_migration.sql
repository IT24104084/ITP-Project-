-- ============================================================
-- SCHEMA MIGRATION: Add image_url column to gigs
-- This makes it explicit that image paths are Supabase Storage URLs
-- Run ONCE in Supabase SQL Editor
-- ============================================================

-- STEP 1: No column changes needed — the existing `image`, `vendor_img`,
-- and `gallery` columns already store text / text[].
-- We just need to ensure gig images are stored as full Supabase Storage URLs.

-- COMMENT for clarity:
COMMENT ON COLUMN public.gigs.image IS 
  'Primary gig cover image. Stored as a full Supabase Storage public URL. e.g. https://<project>.supabase.co/storage/v1/object/public/Gig%20Images/<filename>';

COMMENT ON COLUMN public.gigs.gallery IS 
  'Array of additional gig image URLs. Stored as Supabase Storage public URLs.';

COMMENT ON COLUMN public.gigs.vendor_img IS 
  'Partner/vendor profile image URL. Stored as Supabase Storage public URL or external URL.';
