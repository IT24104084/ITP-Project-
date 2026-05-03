const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const supabaseAdmin = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY, {
  auth: { autoRefreshToken: false, persistSession: false }
});

async function testAddUser() {
  const email = `test_${Date.now()}@ceygo.lk`;
  const password = 'Password123!';
  const full_name = 'Debug User';
  const role = 'Partner';

  console.log(`Testing Auth user creation for ${email}...`);
  
  try {
    const { data: authData, error: authError } = await supabaseAdmin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { full_name, role }
    });

    if (authError) {
      console.error('Auth Error:', authError.message);
      return;
    }

    console.log('Auth user created successfully:', authData.user.id);

    const { data: profileData, error: profileError } = await supabaseAdmin
      .from('users')
      .upsert({
        id: authData.user.id,
        full_name,
        email,
        role,
        status: 'Active'
      })
      .select();

    if (profileError) {
      console.error('Profile Error:', profileError.message);
    } else {
      console.log('Profile created successfully:', profileData[0]);
    }
  } catch (err) {
    console.error('Unexpected Error:', err.message);
  }
}

testAddUser();
