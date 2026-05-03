-- ============================================================
-- CREATE GIG TABLES ONLY
-- Run this in Supabase SQL Editor if schema.sql failed partway.
-- This is safe to re-run (uses IF NOT EXISTS).
-- After this succeeds → run seed.sql
-- ============================================================

-- Gigs table
CREATE TABLE IF NOT EXISTS public.gigs (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  partner_id    uuid REFERENCES public.users(id) ON DELETE CASCADE,
  title         text NOT NULL,
  vendor        text NOT NULL,
  vendor_img    text,
  image         text,
  gallery       text[],
  rating        numeric(3,1) DEFAULT 0,
  reviews_count int DEFAULT 0,
  price         text,
  level         text,
  category      text,
  location      text,
  vendor_since  text,
  vendor_orders int DEFAULT 0,
  vendor_bio    text,
  description   text,
  highlights    text[],
  is_active     boolean DEFAULT true,
  created_at    timestamptz DEFAULT now()
);

-- Gig packages table
CREATE TABLE IF NOT EXISTS public.gig_packages (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gig_id      uuid REFERENCES public.gigs(id) ON DELETE CASCADE,
  name        text NOT NULL CHECK (name IN ('Basic','Standard','Premium')),
  price       int NOT NULL,
  description text,
  delivery    text,
  revisions   int DEFAULT 0,
  includes    text[]
);

-- Gig reviews table
CREATE TABLE IF NOT EXISTS public.gig_reviews (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gig_id     uuid REFERENCES public.gigs(id) ON DELETE CASCADE,
  reviewer   text,
  avatar     text,
  rating     int CHECK (rating BETWEEN 1 AND 5),
  comment    text,
  date       text,
  created_at timestamptz DEFAULT now()
);

-- Enable RLS
ALTER TABLE public.gigs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gig_packages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gig_reviews ENABLE ROW LEVEL SECURITY;

-- RLS Policies (uses DO block to skip if already exists)
DO $$
BEGIN
  -- gigs: public read
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'gigs' AND policyname = 'Anyone can view active gigs'
  ) THEN
    CREATE POLICY "Anyone can view active gigs"
    ON public.gigs FOR SELECT USING (is_active = true);
  END IF;

  -- gigs: partner insert
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'gigs' AND policyname = 'Partners can create gigs'
  ) THEN
    CREATE POLICY "Partners can create gigs"
    ON public.gigs FOR INSERT WITH CHECK (auth.uid() = partner_id);
  END IF;

  -- gigs: partner update
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'gigs' AND policyname = 'Partners can update own gigs'
  ) THEN
    CREATE POLICY "Partners can update own gigs"
    ON public.gigs FOR UPDATE USING (auth.uid() = partner_id);
  END IF;

  -- gigs: partner delete
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'gigs' AND policyname = 'Partners can delete own gigs'
  ) THEN
    CREATE POLICY "Partners can delete own gigs"
    ON public.gigs FOR DELETE USING (auth.uid() = partner_id);
  END IF;

  -- packages: public read
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'gig_packages' AND policyname = 'Anyone can view gig packages'
  ) THEN
    CREATE POLICY "Anyone can view gig packages"
    ON public.gig_packages FOR SELECT USING (true);
  END IF;

  -- reviews: public read
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'gig_reviews' AND policyname = 'Anyone can view gig reviews'
  ) THEN
    CREATE POLICY "Anyone can view gig reviews"
    ON public.gig_reviews FOR SELECT USING (true);
  END IF;
END
$$;

SELECT 'Gig tables created successfully. Now run seed.sql' AS result;
