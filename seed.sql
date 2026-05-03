-- ============================================================
-- CEYGO GIGS SEED DATA
-- Run this in Supabase SQL Editor AFTER running schema.sql
-- ============================================================
-- NOTE: partner_id is NULL for demo gigs (no real partner account).
--       Once real partners create gigs through the UI this won't be needed.

-- Insert gigs and capture their IDs using CTEs

WITH g1 AS (
  INSERT INTO public.gigs (title, vendor, vendor_img, image, gallery, rating, reviews_count, price, level, category, location, vendor_since, vendor_orders, vendor_bio, description, highlights)
  VALUES (
    'I will host an authentic Southern Sri Lankan cooking class in Galle',
    'Kumari Jayawardena',
    '/images/traveler2.png',
    '/images/cooking_class_galle.png',
    ARRAY['/images/cooking_class_galle.png', '/images/cultural_heritage_train_trip.png', '/images/tuktuk_food_tour_colombo.png'],
    4.9, 142, '3,200', 'Top Rated', 'Culinary & Food',
    'Galle Fort, Southern Province', '2022', 312,
    'Professional chef and cultural host from Galle. I''ve been sharing the secrets of Sri Lankan cuisine for over 8 years.',
    'Join me for an immersive cooking class inside a colonial-era kitchen in Galle Fort. You''ll learn to prepare 4 authentic Southern Sri Lankan dishes using fresh spices from my garden — including pol sambol, fish curry, and coconut roti. No experience needed!',
    ARRAY['3-hour hands-on class','All ingredients provided','Recipe booklet to take home','Vegetarian options available','Galle Fort setting']
  ) RETURNING id
),
g2 AS (
  INSERT INTO public.gigs (title, vendor, vendor_img, image, gallery, rating, reviews_count, price, level, category, location, vendor_since, vendor_orders, vendor_bio, description, highlights)
  VALUES (
    'I will take you on a verified ethical elephant safari in Udawalawe',
    'Saman Wildlife',
    '/images/traveler3.png',
    '/images/elephant_safari_udawalawe.png',
    ARRAY['/images/elephant_safari_udawalawe.png', '/images/yala_safari.png', '/images/nine_arches_bridge_sunrise.png'],
    5.0, 89, '8,500', 'Level 2 Seller', 'Nature & Wildlife',
    'Udawalawe National Park', '2021', 201,
    'Certified wildlife guide with 12 years in Sri Lankan national parks. Committed to ethical, low-impact wildlife tourism.',
    'Experience Sri Lanka''s wild elephants the right way. This ethical jeep safari through Udawalawe National Park is led by a certified guide.',
    ARRAY['Certified ethical guide','4x4 open-top jeep','Morning & sunset slots','Binoculars provided','No elephant riding']
  ) RETURNING id
),
g3 AS (
  INSERT INTO public.gigs (title, vendor, vendor_img, image, gallery, rating, reviews_count, price, level, category, location, vendor_since, vendor_orders, vendor_bio, description, highlights)
  VALUES (
    'I will guide a sunset TukTuk food tour around Colombo Fort',
    'Nuwan''s Tuk Tours',
    '/images/traveler1.png',
    '/images/tuktuk_food_tour_colombo.png',
    ARRAY['/images/tuktuk_food_tour_colombo.png', '/images/cooking_class_galle.png', '/images/cultural_heritage_train_trip.png'],
    4.8, 215, '2,800', 'Top Rated', 'Transport',
    'Colombo Fort & Pettah', '2020', 487,
    'Colombo born and raised, I''ve been showing tourists the real city — street food, hidden gems, and local haunts — for 6 years.',
    'Hop into a colorful TukTuk at golden hour and weave through Colombo Fort, Pettah market, and the waterfront. Stop at 6 local food stalls.',
    ARRAY['6 food stops','Sunset timing','Local storytelling','Small group (max 6)','Vegetarian-friendly']
  ) RETURNING id
),
g4 AS (
  INSERT INTO public.gigs (title, vendor, vendor_img, image, gallery, rating, reviews_count, price, level, category, location, vendor_since, vendor_orders, vendor_bio, description, highlights)
  VALUES (
    'I will teach you traditional wooden mask carving in Ambalangoda',
    'Ariyaratne Studio',
    '/images/traveler2.png',
    '/images/mask_carving_ambalangoda.png',
    ARRAY['/images/mask_carving_ambalangoda.png', '/images/cooking_class_galle.png', '/images/ayurvedic_meditation_session_sri_lanka.png'],
    4.9, 67, '5,100', 'Level 1 Seller', 'Local Crafts',
    'Ambalangoda, Southern Province', '2023', 98,
    'Third-generation mask carver from Ambalangoda. Our studio has been crafting traditional Kolam and Raksha masks for over 70 years.',
    'Learn the ancient craft of Sri Lankan wooden mask carving in our family studio. You''ll carve, sand and paint your own miniature mask to take home.',
    ARRAY['Take home your creation','Master carver guidance','All tools provided','Heritage studio setting','2–3 hrs']
  ) RETURNING id
),
g5 AS (
  INSERT INTO public.gigs (title, vendor, vendor_img, image, gallery, rating, reviews_count, price, level, category, location, vendor_since, vendor_orders, vendor_bio, description, highlights)
  VALUES (
    'I will organize a private hike to Nine Arches Bridge at sunrise',
    'Ella Trail Guides',
    '/images/traveler3.png',
    '/images/nine_arches_bridge_sunrise.png',
    ARRAY['/images/nine_arches_bridge_sunrise.png', '/images/elephant_safari_udawalawe.png', '/images/surfing_weligama_reef.png'],
    5.0, 310, '4,000', 'Top Rated', 'Adventure',
    'Ella, Uva Province', '2019', 742,
    'Professional trekking guide based in Ella. Expert in Sri Lanka''s hill country trails, wildlife and photography spots.',
    'Wake before dawn and hike through misty jungle paths to reach the iconic Nine Arches Bridge just as the first train crosses at sunrise.',
    ARRAY['Sunrise timing guaranteed','Private certified guide','Tea estate walk','Train crossing photo op','Complimentary tea']
  ) RETURNING id
),
g6 AS (
  INSERT INTO public.gigs (title, vendor, vendor_img, image, gallery, rating, reviews_count, price, level, category, location, vendor_since, vendor_orders, vendor_bio, description, highlights)
  VALUES (
    'I will craft a customized 3-day cultural heritage itinerary via train',
    'Malini Perera',
    '/images/traveler1.png',
    '/images/cultural_heritage_train_trip.png',
    ARRAY['/images/cultural_heritage_train_trip.png', '/images/nine_arches_bridge_sunrise.png', '/images/mask_carving_ambalangoda.png'],
    4.8, 44, '12,500', 'New Seller', 'Heritage Tours',
    'Island-wide (Train Route)', '2025', 51,
    'Travel curator and heritage enthusiast. I design bespoke, train-based itineraries covering Sri Lanka''s UNESCO sites and hidden gems.',
    'Let me design your perfect 3-day train journey through Sri Lanka''s cultural triangle with day-by-day plan, train bookings, and local dining spots.',
    ARRAY['Fully customized plan','Train ticket booking','3 days / 2 nights','24/7 support during trip','UNESCO sites included']
  ) RETURNING id
),
g7 AS (
  INSERT INTO public.gigs (title, vendor, vendor_img, image, gallery, rating, reviews_count, price, level, category, location, vendor_since, vendor_orders, vendor_bio, description, highlights)
  VALUES (
    'I will teach you how to surf at a hidden reef break in Weligama',
    'Surfer Kasun',
    '/images/traveler2.png',
    '/images/surfing_weligama_reef.png',
    ARRAY['/images/surfing_weligama_reef.png', '/images/elephant_safari_udawalawe.png', '/images/nine_arches_bridge_sunrise.png'],
    4.9, 120, '4,500', 'Level 2 Seller', 'Adventure',
    'Weligama Bay, Southern Coast', '2021', 289,
    'ISA certified surf instructor and lifeguard. Born in Weligama, I know every wave and reef break on this coast.',
    'Learn to surf at one of Sri Lanka''s best beginner-friendly breaks in Weligama Bay with ISA-certified lessons.',
    ARRAY['ISA certified instructor','Board & rash vest included','Hidden reef break','Beginner to advanced','Action photos included']
  ) RETURNING id
),
g8 AS (
  INSERT INTO public.gigs (title, vendor, vendor_img, image, gallery, rating, reviews_count, price, level, category, location, vendor_since, vendor_orders, vendor_bio, description, highlights)
  VALUES (
    'I will host a traditional Ayurvedic healing and meditation session',
    'Dr. Wickramasinghe',
    '/images/traveler3.png',
    '/images/ayurvedic_meditation_session_sri_lanka.png',
    ARRAY['/images/ayurvedic_meditation_session_sri_lanka.png', '/images/cooking_class_galle.png', '/images/mask_carving_ambalangoda.png'],
    5.0, 58, '7,200', 'Verified Pro', 'Wellness',
    'Kandy, Central Province', '2020', 134,
    'Ayurvedic practitioner (BAMS, Colombo) and mindfulness teacher with 15 years of practice.',
    'Restore your body and mind with an authentic Ayurvedic session in a serene Kandy garden setting. Includes dosha consultation, oil massage, herbal steam, and guided meditation.',
    ARRAY['BAMS qualified doctor','Dosha consultation','Herbal steam therapy','Guided meditation','Herbal tea ceremony']
  ) RETURNING id
),
-- ── Packages ────────────────────────────────────────────────────────────
pkg AS (
  INSERT INTO public.gig_packages (gig_id, name, price, description, delivery, revisions, includes)
  SELECT id, 'Basic', 3200, '1 dish + tasting', '3 hrs', 0, ARRAY['1 core recipe','Tasting session','Tea & snacks'] FROM g1 UNION ALL
  SELECT id, 'Standard', 5500, '4 dishes + lunch', '5 hrs', 0, ARRAY['4 full recipes','Sit-down lunch','Spice kit','Recipe booklet'] FROM g1 UNION ALL
  SELECT id, 'Premium', 9000, 'Private full-day experience', '8 hrs', 0, ARRAY['6 recipes','Market visit','Lunch + dinner','Spice kit','Certificate','Transfer included'] FROM g1 UNION ALL

  SELECT id, 'Basic', 8500, '3-hour morning safari', '3 hrs', 0, ARRAY['3hr jeep safari','Guide','Entry tickets','Water'] FROM g2 UNION ALL
  SELECT id, 'Standard', 14000, 'Full-day safari + lunch', '7 hrs', 0, ARRAY['7hr safari','Packed lunch','2 game drives','Binoculars'] FROM g2 UNION ALL
  SELECT id, 'Premium', 22000, '2-day safari + lodge stay', '2 days', 0, ARRAY['2-day safari','Lodge stay','All meals','Night walk','Transfer'] FROM g2 UNION ALL

  SELECT id, 'Basic', 2800, '2hr tour, 4 stops', '2 hrs', 0, ARRAY['TukTuk ride','4 food tastings','Guide','Water'] FROM g3 UNION ALL
  SELECT id, 'Standard', 4500, '3hr tour, 6 stops + drinks', '3 hrs', 0, ARRAY['6 tastings','King Coconut drinks','Night market visit','Photo stops'] FROM g3 UNION ALL
  SELECT id, 'Premium', 7500, 'Private group tour + rooftop', '4 hrs', 0, ARRAY['Private TukTuk','8 tastings','Rooftop bar visit','Transfer','Souvenir'] FROM g3 UNION ALL

  SELECT id, 'Basic', 5100, 'Miniature mask class', '2 hrs', 0, ARRAY['Mini mask','All tools','Painting','Take-home'] FROM g4 UNION ALL
  SELECT id, 'Standard', 8500, 'Full mask + studio tour', '4 hrs', 0, ARRAY['Full mask','Studio tour','History talk','Certificate'] FROM g4 UNION ALL
  SELECT id, 'Premium', 15000, '2-day master carving workshop', '2 days', 0, ARRAY['3 masks','Advanced techniques','Museum visit','Lunch','Certificate'] FROM g4 UNION ALL

  SELECT id, 'Basic', 4000, 'Sunrise bridge hike', '3 hrs', 0, ARRAY['Guide','Sunrise hike','Tea stop','Train photo op'] FROM g5 UNION ALL
  SELECT id, 'Standard', 7000, 'Full hill country day', '7 hrs', 0, ARRAY['3 viewpoints','Ella Rock option','Packed breakfast','Transfer'] FROM g5 UNION ALL
  SELECT id, 'Premium', 12000, '2-day photographer''s trail', '2 days', 0, ARRAY['Drone shots','2 trails','Accommodation','All meals','Photo edits'] FROM g5 UNION ALL

  SELECT id, 'Basic', 12500, 'Digital itinerary only', '2 days', 1, ARRAY['Day-by-day plan','Train schedule','Site entry info','1 revision'] FROM g6 UNION ALL
  SELECT id, 'Standard', 22000, 'Itinerary + bookings', '3 days', 2, ARRAY['All bookings made','Guesthouse selection','Dining guide','Emergency contact'] FROM g6 UNION ALL
  SELECT id, 'Premium', 38000, 'Fully guided 3-day tour', '3 days', 0, ARRAY['Personal guide','All transport','Accommodation','All meals','Emergency support'] FROM g6 UNION ALL

  SELECT id, 'Basic', 4500, '2hr beginner lesson', '2 hrs', 0, ARRAY['2hr lesson','Board + vest','Beach safety','Action photos'] FROM g7 UNION ALL
  SELECT id, 'Standard', 8000, 'Full-day surf course', '6 hrs', 0, ARRAY['3 sessions','Video analysis','Reef break session','Lunch'] FROM g7 UNION ALL
  SELECT id, 'Premium', 18000, '3-day surf camp', '3 days', 0, ARRAY['Daily coaching','Surf theory','All gear','Accommodation','Meals'] FROM g7 UNION ALL

  SELECT id, 'Basic', 7200, '90-min healing session', '90 mins', 0, ARRAY['Consultation','Oil massage','Herbal tea'] FROM g8 UNION ALL
  SELECT id, 'Standard', 13500, '3-hour full treatment', '3 hrs', 0, ARRAY['Massage','Steam therapy','Meditation','Herbal kit'] FROM g8 UNION ALL
  SELECT id, 'Premium', 28000, 'Full-day Panchakarma', '8 hrs', 0, ARRAY['5 therapies','Yoga session','Ayurvedic lunch','Herb kit','Follow-up'] FROM g8
  RETURNING id
),
-- ── Reviews ─────────────────────────────────────────────────────────────
rev AS (
  INSERT INTO public.gig_reviews (gig_id, reviewer, avatar, rating, comment, date)
  SELECT id, 'Emily J.', 'EJ', 5, 'Absolutely loved it! Kumari is such a warm host and the food was incredible.', 'Mar 10, 2026' FROM g1 UNION ALL
  SELECT id, 'Lucas M.', 'LM', 5, 'Best experience in Sri Lanka. The curry we made was better than any restaurant.', 'Feb 28, 2026' FROM g1 UNION ALL
  SELECT id, 'Aiko T.', 'AT', 4, 'Great fun, very authentic. The pol sambol recipe alone was worth it!', 'Feb 15, 2026' FROM g1 UNION ALL

  SELECT id, 'Sophie M.', 'SM', 5, 'Saw over 40 elephants! Saman is incredibly knowledgeable and passionate.', 'Mar 5, 2026' FROM g2 UNION ALL
  SELECT id, 'Omar H.', 'OH', 5, 'The most ethical wildlife experience I''ve had anywhere in Asia.', 'Feb 20, 2026' FROM g2 UNION ALL

  SELECT id, 'Clara D.', 'CD', 5, 'Best evening in Colombo! The kottu stop was life-changing.', 'Mar 12, 2026' FROM g3 UNION ALL
  SELECT id, 'James W.', 'JW', 5, 'Nuwan is hilarious and knows every corner of the city.', 'Mar 1, 2026' FROM g3 UNION ALL
  SELECT id, 'Yuki S.', 'YS', 4, 'Great fun, a little rushed at some stops but overall fantastic.', 'Feb 18, 2026' FROM g3 UNION ALL

  SELECT id, 'Anna B.', 'AB', 5, 'Such a unique experience. My mask is now the centerpiece of my living room!', 'Mar 8, 2026' FROM g4 UNION ALL
  SELECT id, 'Raj P.', 'RP', 5, 'The family is so welcoming. Incredibly skilled artisans.', 'Feb 22, 2026' FROM g4 UNION ALL

  SELECT id, 'Emily J.', 'EJ', 5, 'The mist, the train, the bridge — it was like a dream. Worth every rupee.', 'Mar 15, 2026' FROM g5 UNION ALL
  SELECT id, 'Lucas M.', 'LM', 5, 'Our guide knew exactly when the train would arrive. Perfectly timed.', 'Mar 3, 2026' FROM g5 UNION ALL
  SELECT id, 'Clara D.', 'CD', 5, 'Got the best photos of my entire trip to Sri Lanka here.', 'Feb 25, 2026' FROM g5 UNION ALL

  SELECT id, 'Sophie M.', 'SM', 5, 'Malini thought of everything! The train journey was the highlight of our holiday.', 'Mar 1, 2026' FROM g6 UNION ALL
  SELECT id, 'Omar H.', 'OH', 4, 'Very detailed itinerary, saved us hours of research.', 'Feb 10, 2026' FROM g6 UNION ALL

  SELECT id, 'James W.', 'JW', 5, 'Kasun is a phenomenal teacher. I was standing up on waves by day 2!', 'Mar 9, 2026' FROM g7 UNION ALL
  SELECT id, 'Aiko T.', 'AT', 5, 'The hidden reef break was incredible. Felt like a local secret.', 'Feb 28, 2026' FROM g7 UNION ALL

  SELECT id, 'Anna B.', 'AB', 5, 'I have never felt so relaxed in my life. Dr. W is exceptional.', 'Mar 7, 2026' FROM g8 UNION ALL
  SELECT id, 'Raj P.', 'RP', 5, 'Completely transformed my wellbeing. Booked the Premium and it was worth every rupee.', 'Feb 14, 2026' FROM g8
  RETURNING id
)
SELECT 'Seed complete: 8 gigs, 24 packages, 19 reviews inserted.' AS result;
