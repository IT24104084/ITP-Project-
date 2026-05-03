const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_KEY);

async function checkGigs() {
  console.log('--- Checking Storage Buckets ---');
  const { data: buckets, error: bucketError } = await supabase.storage.listBuckets();
  
  if (bucketError) {
    console.error('Error listing buckets:', bucketError);
  } else {
    const gigBucket = buckets.find(b => b.name === 'Gig Images');
    if (gigBucket) {
      console.log(`Bucket "Gig Images" found. Public: ${gigBucket.public}`);
    } else {
      console.log('Bucket "Gig Images" NOT FOUND.');
      console.log('Available buckets:', buckets.map(b => b.name).join(', '));
    }
  }

  console.log('\n--- Gigs Table Data ---');
  const { data, error } = await supabase
    .from('gigs')
    .select('id, title, image, vendor_img')
    .limit(5);

  if (error) {
    console.error('Error fetching gigs:', error);
    return;
  }

  data.forEach((gig, index) => {
    console.log(`\n[Gig ${index + 1}]`);
    console.log(`Title: ${gig.title}`);
    console.log(`Image: ${gig.image}`);
    console.log(`Vendor Img: ${gig.vendor_img}`);
  });
}

checkGigs();
