-- 1. Create a table for Public Profiles
CREATE TABLE public.users (
  id uuid NOT NULL REFERENCES auth.users ON DELETE CASCADE,
  full_name text,
  email text,
  role text CHECK (role IN ('Partner', 'Traveler')),
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,

  PRIMARY KEY (id)
);

-- 2. Turn on Row Level Security (RLS) safely
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Allow users to read their own profile
CREATE POLICY "Users can view own profile" 
ON public.users FOR SELECT 
USING (auth.uid() = id);

-- Allow users to update their own profile
CREATE POLICY "Users can update own profile" 
ON public.users FOR UPDATE 
USING (auth.uid() = id);

-- (Optional) If Partners need to be publicly visible, uncomment below:
-- CREATE POLICY "Profiles are public" ON public.users FOR SELECT USING (true);


-- 3. Create a Function that automatically fires when someone signs up
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  -- COALESCE handles both email/password signups ('full_name') and Google OAuth ('name')
  INSERT INTO public.users (id, full_name, email, role)
  VALUES (
    new.id,
    COALESCE(
      new.raw_user_meta_data->>'full_name',   -- Email/Password signup
      new.raw_user_meta_data->>'name'         -- Google OAuth
    ),
    new.email,
    COALESCE(new.raw_user_meta_data->>'role', 'Traveler') -- Defaults to Traveler if missing
  )
  ON CONFLICT (id) DO NOTHING;  -- Prevents crash if user already exists
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- 4. Create the Trigger on the hidden auth.users table
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- ==========================================
-- ROLE-BASED ACCESS CONTROL (RBAC) SETUP
-- ==========================================

-- 5. Helper Function to securely get the user's role from public.users
CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS text
LANGUAGE sql SECURITY DEFINER
AS $$
  SELECT role FROM public.users WHERE id = auth.uid();
$$;

-- ==========================================
-- OPERATIONAL TABLES
-- ==========================================

-- 6. Create Tours Table
CREATE TABLE IF NOT EXISTS public.tours (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  title text NOT NULL,
  description text,
  price numeric NOT NULL,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 7. Enable RLS on Tours
ALTER TABLE public.tours ENABLE ROW LEVEL SECURITY;

-- 8. RLS Policies for Tours
-- Anyone (or just authenticated Travelers) can view tours
CREATE POLICY "Anyone can view tours"
ON public.tours FOR SELECT
USING (true);

-- Only Partners can create tours
CREATE POLICY "Partners can insert tours"
ON public.tours FOR INSERT 
WITH CHECK (public.get_user_role() = 'Partner');

-- Only Partners can update tours
CREATE POLICY "Partners can update tours"
ON public.tours FOR UPDATE 
USING (public.get_user_role() = 'Partner')
WITH CHECK (public.get_user_role() = 'Partner');

-- Only Partners can delete tours
CREATE POLICY "Partners can delete tours"
ON public.tours FOR DELETE
USING (public.get_user_role() = 'Partner');

-- ==========================================
-- GIGS / SERVICES TABLES
-- ==========================================

-- 9. Create Services Table (Gigs)
CREATE TABLE IF NOT EXISTS public.services (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  partner_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  title text NOT NULL,
  description text,
  price numeric NOT NULL,
  status text CHECK (status IN ('Active', 'Paused', 'Draft')) DEFAULT 'Draft',
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 10. Enable RLS on Services
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;

-- 11. RLS Policies for Services
-- Anyone can view Active services
CREATE POLICY "Anyone can view active services"
ON public.services FOR SELECT
USING (status = 'Active');

-- Partners can view all their own services (even drafts/paused)
CREATE POLICY "Partners can view own services"
ON public.services FOR SELECT
USING (auth.uid() = partner_id);

-- Only Partners can create services (must assign themselves as partner_id)
CREATE POLICY "Partners can insert services"
ON public.services FOR INSERT 
WITH CHECK (public.get_user_role() = 'Partner' AND auth.uid() = partner_id);

-- Only Partners can update their own services
CREATE POLICY "Partners can update own services"
ON public.services FOR UPDATE 
USING (auth.uid() = partner_id)
WITH CHECK (auth.uid() = partner_id);

-- Only Partners can delete their own services
CREATE POLICY "Partners can delete own services"
ON public.services FOR DELETE
USING (auth.uid() = partner_id);

-- ==========================================
-- ORDERS TABLE
-- ==========================================

-- 12. Create Orders Table
CREATE TABLE IF NOT EXISTS public.orders (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  service_id uuid REFERENCES public.services(id) ON DELETE RESTRICT NOT NULL,
  traveler_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  partner_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  status text CHECK (status IN ('Pending', 'Confirmed', 'In Progress', 'Completed', 'Cancelled')) DEFAULT 'Pending',
  total_price numeric NOT NULL,
  due_date timestamp with time zone,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 13. Enable RLS on Orders
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

-- 14. RLS Policies for Orders
-- Partners see their own received orders
CREATE POLICY "Partners can view own orders"
ON public.orders FOR SELECT
USING (auth.uid() = partner_id);

-- Travelers see the orders they placed
CREATE POLICY "Travelers can view own orders"
ON public.orders FOR SELECT
USING (auth.uid() = traveler_id);

-- Only Travelers can create an order
CREATE POLICY "Travelers can create orders"
ON public.orders FOR INSERT
WITH CHECK (public.get_user_role() = 'Traveler' AND auth.uid() = traveler_id);

-- Both Partners and Travelers can update order status depending on the state, but we'll allow basic updates for both on their own orders for now
CREATE POLICY "Participants can update own orders"
ON public.orders FOR UPDATE
USING (auth.uid() = partner_id OR auth.uid() = traveler_id)
WITH CHECK (auth.uid() = partner_id OR auth.uid() = traveler_id);

-- ==========================================
-- MESSAGES TABLE (INBOX)
-- ==========================================

-- 15. Create Messages Table
CREATE TABLE IF NOT EXISTS public.messages (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  order_id uuid REFERENCES public.orders(id) ON DELETE CASCADE,
  sender_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  receiver_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  content text NOT NULL,
  is_read boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 16. Enable RLS on Messages
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- 17. RLS Policies for Messages
-- Users can view messages they sent or received
CREATE POLICY "Users can view own messages"
ON public.messages FOR SELECT
USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

-- Users can send messages
CREATE POLICY "Users can insert messages"
ON public.messages FOR INSERT
WITH CHECK (auth.uid() = sender_id);

-- Users can update messages (e.g. mark as read)
CREATE POLICY "Users can update own received messages"
ON public.messages FOR UPDATE
USING (auth.uid() = receiver_id)
WITH CHECK (auth.uid() = receiver_id);

-- ==========================================
-- EARNINGS TABLE
-- ==========================================

-- 18. Create Earnings Table
CREATE TABLE IF NOT EXISTS public.earnings (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  partner_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  order_id uuid REFERENCES public.orders(id) ON DELETE CASCADE NOT NULL,
  amount numeric NOT NULL,
  status text CHECK (status IN ('Pending', 'Cleared', 'Withdrawn')) DEFAULT 'Pending',
  cleared_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 19. Enable RLS on Earnings
ALTER TABLE public.earnings ENABLE ROW LEVEL SECURITY;

-- 20. RLS Policies for Earnings
-- Only Partners can see their own earnings
CREATE POLICY "Partners can view own earnings"
ON public.earnings FOR SELECT
USING (auth.uid() = partner_id);

-- Earnings are securely handled by the backend (Service Role bypassing RLS), so clients should NEVER be able to insert or update earnings manually.
CREATE POLICY "Partners can view but NOT insert directly"
ON public.earnings FOR INSERT
WITH CHECK (false); 

CREATE POLICY "Partners can view but NOT update directly"
ON public.earnings FOR UPDATE
USING (false)
WITH CHECK (false);

-- ==========================================
-- REVIEWS TABLE
-- ==========================================

-- 21. Create Reviews Table
CREATE TABLE IF NOT EXISTS public.reviews (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  order_id uuid REFERENCES public.orders(id) ON DELETE CASCADE UNIQUE, -- One review per order
  partner_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  traveler_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  rating integer CHECK (rating >= 1 AND rating <= 5) NOT NULL,
  comment text,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 22. Enable RLS on Reviews
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

-- 23. RLS Policies for Reviews
-- Anyone can read reviews
CREATE POLICY "Anyone can view reviews"
ON public.reviews FOR SELECT
USING (true);

-- Only Travelers can write a review. 
-- (Strict condition: Backend should also verify the order status is 'Completed' before inserting!)
CREATE POLICY "Travelers can insert reviews"
ON public.reviews FOR INSERT
WITH CHECK (public.get_user_role() = 'Traveler' AND auth.uid() = traveler_id);

-- Travelers can update their own review
CREATE POLICY "Travelers can update own reviews"
ON public.reviews FOR UPDATE
USING (auth.uid() = traveler_id)
WITH CHECK (auth.uid() = traveler_id);

-- Travelers can delete their own review
CREATE POLICY "Travelers can delete own reviews"
ON public.reviews FOR DELETE
USING (auth.uid() = traveler_id);

-- ==========================================
-- LOCATIONS TABLE (SRI LANKA)
-- ==========================================

-- 24. Create Locations Table
CREATE TABLE IF NOT EXISTS public.locations (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  name text NOT NULL UNIQUE,
  type text CHECK (type IN ('District', 'City')),
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 25. Enable RLS on Locations
ALTER TABLE public.locations ENABLE ROW LEVEL SECURITY;

-- 26. RLS Policies for Locations
-- Anyone can view locations (for frontend dropdowns)
CREATE POLICY "Anyone can view locations"
ON public.locations FOR SELECT
USING (true);

-- Only backend Service Role can insert/update locations
CREATE POLICY "Service Role ONLY manages locations"
ON public.locations FOR INSERT
WITH CHECK (false);

CREATE POLICY "Service Role ONLY updates locations"
ON public.locations FOR UPDATE
USING (false)
WITH CHECK (false);

CREATE POLICY "Service Role ONLY deletes locations"
ON public.locations FOR DELETE
USING (false);

-- 27. Pre-populate default Sri Lankan Districts & Hubs
INSERT INTO public.locations (name, type) VALUES
('Colombo', 'District'), ('Gampaha', 'District'), ('Kalutara', 'District'),
('Kandy', 'District'), ('Matale', 'District'), ('Nuwara Eliya', 'District'),
('Galle', 'District'), ('Matara', 'District'), ('Hambantota', 'District'),
('Jaffna', 'District'), ('Kilinochchi', 'District'), ('Mannar', 'District'), ('Vavuniya', 'District'), ('Mullaitivu', 'District'),
('Batticaloa', 'District'), ('Ampara', 'District'), ('Trincomalee', 'District'),
('Kurunegala', 'District'), ('Puttalam', 'District'),
('Anuradhapura', 'District'), ('Polonnaruwa', 'District'),
('Badulla', 'District'), ('Moneragala', 'District'),
('Ratnapura', 'District'), ('Kegalle', 'District'),
('Ella', 'City'), ('Sigiriya', 'City'), ('Mirissa', 'City'), ('Arugam Bay', 'City'),
('Hikkaduwa', 'City'), ('Unawatuna', 'City'), ('Bentota', 'City'), ('Negombo', 'City'),
('Dambulla', 'City'), ('Yala', 'City'), ('Udawalawe', 'City')
ON CONFLICT (name) DO NOTHING;

-- 28. Link Tours and Services to Locations
-- Note for deployment: These columns will become required in frontend, but we allow NULL here initially to avoid breaking existing development data.
ALTER TABLE public.tours 
ADD COLUMN IF NOT EXISTS location_id uuid REFERENCES public.locations(id) ON DELETE RESTRICT;

ALTER TABLE public.services 
ADD COLUMN IF NOT EXISTS location_id uuid REFERENCES public.locations(id) ON DELETE RESTRICT;

-- ==========================================
-- PAYMENTS INTEGRATION
-- ==========================================

-- 29. Add payment transaction ID tracking to Orders
-- This will store the receipt or intent ID given by Stripe/PayHere when a Traveler purchases a Gig
ALTER TABLE public.orders 
ADD COLUMN IF NOT EXISTS stripe_payment_id text UNIQUE;

-- ==========================================
-- WISHLISTS TABLE
-- ==========================================

-- 30. Create Wishlists Table
CREATE TABLE IF NOT EXISTS public.wishlists (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  traveler_id uuid REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  service_id uuid REFERENCES public.services(id) ON DELETE CASCADE NOT NULL,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
  UNIQUE(traveler_id, service_id) -- A user can't wishlist the exact same gig twice
);

-- 31. Enable RLS on Wishlists
ALTER TABLE public.wishlists ENABLE ROW LEVEL SECURITY;

-- 32. RLS Policies for Wishlists
-- Travelers can only view their own wishlists
CREATE POLICY "Travelers can view own wishlist"
ON public.wishlists FOR SELECT
USING (auth.uid() = traveler_id);

-- Travelers can only insert into their own wishlist
CREATE POLICY "Travelers can insert into own wishlist"
ON public.wishlists FOR INSERT
WITH CHECK (public.get_user_role() = 'Traveler' AND auth.uid() = traveler_id);

-- Travelers can delete from their own wishlist
CREATE POLICY "Travelers can delete from own wishlist"
ON public.wishlists FOR DELETE
USING (auth.uid() = traveler_id);

-- ==========================================
-- USER VERIFICATION & PROFILES
-- ==========================================

-- 33. Allow users to update their own profile (MISSING - this was causing silent save failures)
CREATE POLICY "Users can update own profile"
ON public.users FOR UPDATE
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- 34. Add Profile Extensions to Users Table
ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS bio text,
ADD COLUMN IF NOT EXISTS avatar_base64 text;

-- ==========================================
-- GIGS SYSTEM
-- ==========================================

-- 35. Gigs table (created by Partners)
CREATE TABLE IF NOT EXISTS public.gigs (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  partner_id    uuid REFERENCES public.users(id) ON DELETE CASCADE,
  title         text NOT NULL,
  vendor        text NOT NULL,
  vendor_img    text,
  image         text,
  gallery       text[],           -- array of image URLs
  rating        numeric(3,1) DEFAULT 0,
  reviews_count int DEFAULT 0,
  price         text,             -- display price e.g. "3,200"
  level         text,             -- "Top Rated", "Level 2 Seller" etc.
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

-- NOTE: image, vendor_img, and gallery columns store public Supabase Storage URLs.
-- Bucket: "Gig Images"
-- Public URL format: https://<project-ref>.supabase.co/storage/v1/object/public/Gig%20Images/<filename>
-- See sql/storage_policy.sql for bucket RLS policies.

-- 36. Gig packages (Basic / Standard / Premium per gig)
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

-- 37. Gig reviews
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

-- RLS for gigs
ALTER TABLE public.gigs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gig_packages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gig_reviews ENABLE ROW LEVEL SECURITY;

-- Traveler / public: can read all active gigs
CREATE POLICY "Anyone can view active gigs"
ON public.gigs FOR SELECT USING (is_active = true);

-- Partners: can insert their own gigs
CREATE POLICY "Partners can create gigs"
ON public.gigs FOR INSERT
WITH CHECK (auth.uid() = partner_id);

-- Partners: can update their own gigs
CREATE POLICY "Partners can update own gigs"
ON public.gigs FOR UPDATE
USING (auth.uid() = partner_id);

-- Partners: can delete their own gigs
CREATE POLICY "Partners can delete own gigs"
ON public.gigs FOR DELETE
USING (auth.uid() = partner_id);

-- Packages & reviews: readable by all
CREATE POLICY "Anyone can view gig packages"
ON public.gig_packages FOR SELECT USING (true);

CREATE POLICY "Anyone can view gig reviews"
ON public.gig_reviews FOR SELECT USING (true);

