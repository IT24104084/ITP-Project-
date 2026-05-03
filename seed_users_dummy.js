const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_KEY);

const dummyUsers = [
  {
    id: 'd9b0e1e1-e1e1-e1e1-e1e1-d9b0e1e1e1e1', // Mock UUID
    full_name: 'Super Admin',
    email: 'admin@ceygo.lk',
    role: 'Admin',
    status: 'Active',
    phone: '+94 77 123 4567'
  },
  {
    id: 'd9b0e1e1-e1e1-e1e1-e1e1-d9b0e1e1e1e2',
    full_name: 'Nuwan Perera',
    email: 'nuwan@ceygo.lk',
    role: 'Partner',
    status: 'Active',
    phone: '+94 71 987 6543'
  },
  {
    id: 'd9b0e1e1-e1e1-e1e1-e1e1-d9b0e1e1e1e3',
    full_name: 'Maya Silva',
    email: 'maya@ceygo.lk',
    role: 'Traveler',
    status: 'Active',
    phone: '+94 76 543 2109'
  }
];

async function seed() {
  console.log('Attempting to seed dummy users into public.users...');
  
  for (const user of dummyUsers) {
    const { data, error } = await supabase
      .from('users')
      .upsert(user);

    if (error) {
      console.error(`Failed to seed user ${user.full_name}:`, error.message);
      if (error.message.includes('foreign key constraint')) {
        console.warn('Note: Insertion failed because of Foreign Key reference to auth.users. This is expected on real Supabase instances.');
      }
    } else {
      console.log(`Successfully seeded/updated user: ${user.full_name}`);
    }
  }
}

seed();
