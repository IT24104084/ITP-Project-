-- ============================================================
-- STEP 2: UPDATE GIG IMAGE URLs TO SUPABASE STORAGE
-- ============================================================
-- Run this AFTER:
--   1. seed.sql has been run (gig details are in the DB)
--   2. All images have been uploaded to the "Gig Images" bucket
--
-- ⚠️ REPLACE "YOUR_PROJECT_REF" with your actual Supabase
--    project reference ID (Project Settings → API → Reference ID)
--    e.g. "abcdefghijklmnop"
-- ============================================================

-- Helper: set the base URL once here for easy editing
-- (PostgreSQL doesn't support variables in plain SQL, so just
--  find-and-replace YOUR_PROJECT_REF before running)

-- ── Gig 1: Cooking Class Galle ───────────────────────────────────────────────
UPDATE public.gigs SET
  image      = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cooking_class_galle.png',
  vendor_img = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler2.png',
  gallery    = ARRAY[
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cooking_class_galle.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cultural_heritage_train_trip.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/tuktuk_food_tour_colombo.png'
  ]
WHERE title = 'I will host an authentic Southern Sri Lankan cooking class in Galle';

-- ── Gig 2: Elephant Safari Udawalawe ─────────────────────────────────────────
UPDATE public.gigs SET
  image      = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/elephant_safari_udawalawe.png',
  vendor_img = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler3.png',
  gallery    = ARRAY[
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/elephant_safari_udawalawe.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/yala_safari.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/nine_arches_bridge_sunrise.png'
  ]
WHERE title = 'I will take you on a verified ethical elephant safari in Udawalawe';

-- ── Gig 3: TukTuk Food Tour Colombo ──────────────────────────────────────────
UPDATE public.gigs SET
  image      = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/tuktuk_food_tour_colombo.png',
  vendor_img = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler1.png',
  gallery    = ARRAY[
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/tuktuk_food_tour_colombo.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cooking_class_galle.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cultural_heritage_train_trip.png'
  ]
WHERE title = 'I will guide a sunset TukTuk food tour around Colombo Fort';

-- ── Gig 4: Mask Carving Ambalangoda ──────────────────────────────────────────
UPDATE public.gigs SET
  image      = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/mask_carving_ambalangoda.png',
  vendor_img = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler2.png',
  gallery    = ARRAY[
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/mask_carving_ambalangoda.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cooking_class_galle.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/ayurvedic_meditation_session_sri_lanka.png'
  ]
WHERE title = 'I will teach you traditional wooden mask carving in Ambalangoda';

-- ── Gig 5: Nine Arches Bridge Sunrise ────────────────────────────────────────
UPDATE public.gigs SET
  image      = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/nine_arches_bridge_sunrise.png',
  vendor_img = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler3.png',
  gallery    = ARRAY[
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/nine_arches_bridge_sunrise.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/elephant_safari_udawalawe.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/surfing_weligama_reef.png'
  ]
WHERE title = 'I will organize a private hike to Nine Arches Bridge at sunrise';

-- ── Gig 6: Cultural Heritage Train Trip ──────────────────────────────────────
UPDATE public.gigs SET
  image      = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cultural_heritage_train_trip.png',
  vendor_img = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler1.png',
  gallery    = ARRAY[
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cultural_heritage_train_trip.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/nine_arches_bridge_sunrise.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/mask_carving_ambalangoda.png'
  ]
WHERE title = 'I will craft a customized 3-day cultural heritage itinerary via train';

-- ── Gig 7: Surfing Weligama ───────────────────────────────────────────────────
UPDATE public.gigs SET
  image      = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/surfing_weligama_reef.png',
  vendor_img = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler2.png',
  gallery    = ARRAY[
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/surfing_weligama_reef.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/elephant_safari_udawalawe.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/nine_arches_bridge_sunrise.png'
  ]
WHERE title = 'I will teach you how to surf at a hidden reef break in Weligama';

-- ── Gig 8: Ayurvedic Session ──────────────────────────────────────────────────
UPDATE public.gigs SET
  image      = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/ayurvedic_meditation_session_sri_lanka.png',
  vendor_img = 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler3.png',
  gallery    = ARRAY[
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/ayurvedic_meditation_session_sri_lanka.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/cooking_class_galle.png',
    'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/mask_carving_ambalangoda.png'
  ]
WHERE title = 'I will host a traditional Ayurvedic healing and meditation session';

-- ── Confirm ────────────────────────────────────────────────────────────────────
SELECT id, title, image IS NOT NULL AS has_image, vendor_img IS NOT NULL AS has_vendor_img
FROM public.gigs
ORDER BY created_at;
