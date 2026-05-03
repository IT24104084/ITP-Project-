const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_KEY);

async function checkUsers() {
  try {
    const { data, error, count } = await supabase
      .from('users')
      .select('*', { count: 'exact' });

    if (error) {
      console.error('Error fetching users:', error);
      return;
    }

    console.log('Total users found:', count);
    console.log('Users data:', JSON.stringify(data, null, 2));
  } catch (err) {
    console.error('Exception:', err);
  }
}

checkUsers();
