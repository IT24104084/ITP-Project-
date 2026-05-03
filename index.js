const express = require('express');
const cors = require('cors');
require('dotenv').config();
const { createClient } = require('@supabase/supabase-js');
const crypto = require('crypto');

// Initialize the Express application
const app = express();

// Middleware setup
app.use(cors()); // Allow requests from your Next.js frontend
app.use(express.json()); // Parse incoming JSON payloads from HTTP requests

// Initialize the Supabase client using environment variables
const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_KEY);

// Initialize the Supabase Admin client (requires Service Role Key)
const supabaseAdmin = process.env.SUPABASE_SERVICE_ROLE_KEY 
  ? createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY, {
      auth: { autoRefreshToken: false, persistSession: false }
    })
  : null;

// Basic health-check route to verify the server is running
app.get('/', (req, res) => {
  res.send('Ceygo Backend is Running! 🚀');
});

// API route to get all gigs from the Supabase database
app.get('/api/gigs', async (req, res) => {
  try {
    const { partner_id, all, category } = req.query;
    
    // SECURITY: Requirement: partner_id OR all=true (for admins)
    if (!partner_id && all !== 'true') {
      console.warn('[GET] Blocked: No partner_id or admin flag provided.');
      return res.status(200).json({ data: [], message: 'Please provide a partner_id or admin access' });
    }

    console.log(`[GET] Fetching gigs. Mode: ${all === 'true' ? 'ADMIN (All)' : `Partner: ${partner_id}`}`);

    let query = supabase.from('gigs').select('*');

    // Apply partner filter only if not in ADMIN mode
    if (all !== 'true' && partner_id) {
      query = query.eq('partner_id', partner_id);
    }
    
    if (category) {
      query = query.eq('category', category);
    }

    const { data, error } = await query.order('created_at', { ascending: false });

    if (error) throw error;
    res.status(200).json({ data });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// --- USER MANAGEMENT API ROUTES ---

// API route to get all users from the public.users table
app.get('/api/users', async (req, res) => {
  try {
    console.log('[GET] Fetching all system users...');
    const { data, error } = await supabase
      .from('users')
      .select('*')
      .order('created_at', { ascending: false });

    if (error) throw error;
    res.status(200).json({ data });
  } catch (error) {
    console.error(`[GET] Error fetching users: ${error.message}`);
    res.status(400).json({ error: error.message });
  }
});

// API route to update a user's role or status
app.put('/api/users/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { role, status, full_name } = req.body;
    
    console.log(`[PUT] Updating user ${id}: Role=${role}, Status=${status}, Name=${full_name}`);

    // 1. Sync to Supabase Auth Metadata if admin API is available
    if (supabaseAdmin && (role || full_name)) {
      const updateAuthData = {};
      if (role) updateAuthData.role = role;
      if (full_name) updateAuthData.full_name = full_name;

      console.log(`[PUT] Syncing to Auth Metadata for user ${id}...`);
      const { error: authError } = await supabaseAdmin.auth.admin.updateUserById(id, {
        user_metadata: updateAuthData
      });

      if (authError) {
        console.warn(`[PUT] Warning: Unified Auth Sync failed: ${authError.message}`);
        // We continue anyway so the DB table is still updated
      }
    }

    // 2. Update the public.users database table
    const updateData = {};
    if (role) updateData.role = role;
    if (status) updateData.status = status;
    if (full_name) updateData.full_name = full_name;

    const { data, error } = await supabase
      .from('users')
      .update(updateData)
      .eq('id', id)
      .select();

    if (error) throw error;
    res.status(200).json({ message: 'User updated successfully!', data });
  } catch (error) {
    console.error(`[PUT] Error updating user: ${error.message}`);
    res.status(400).json({ error: error.message });
  }
});

// API route to delete a user
app.delete('/api/users/:id', async (req, res) => {
  try {
    const { id } = req.params;
    console.log(`[DELETE] Deleting user with ID: ${id}`);

    // 1. Delete from Supabase Auth if admin API is available
    if (supabaseAdmin) {
      console.log(`[DELETE] Removing user ${id} from Authentication system...`);
      const { error: authError } = await supabaseAdmin.auth.admin.deleteUser(id);
      if (authError) {
        console.warn(`[DELETE] Warning: Auth deletion failed or user already gone: ${authError.message}`);
        // We continue because they might only exist in the public users table
      }
    }

    // 2. Delete from public.users table
    // (Note: If ON DELETE CASCADE is set up, this might already be gone)
    const { error } = await supabase
      .from('users')
      .delete()
      .eq('id', id);

    if (error) throw error;
    res.status(200).json({ message: 'User deleted successfully!' });
  } catch (error) {
    console.error(`[DELETE] Error deleting user: ${error.message}`);
    res.status(400).json({ error: error.message });
  }
});

// API route to add a new user
app.post('/api/users', async (req, res) => {
  try {
    const { full_name, email, password, role, status, phone } = req.body;
    console.log(`[POST] Adding new user: ${full_name} (${email})`);

    let userId;

    if (supabaseAdmin && password) {
      console.log('Using Supabase Admin API to create Auth user...');
      const { data: authData, error: authError } = await supabaseAdmin.auth.admin.createUser({
        email,
        password,
        email_confirm: true,
        user_metadata: { full_name, role: role || 'Traveler' }
      });

      if (authError) throw authError;
      userId = authData.user.id;
      console.log(`Auth user created successfully: ${userId}`);
    } else {
      console.warn('Falling back to public.users direct insert (No Admin API or Password)');
      userId = crypto.randomUUID();
    }

    // Ensure the profile exists in public.users (in case the trigger didn't run or we bypassed it)
    const { data, error } = await supabase
      .from('users')
      .upsert({
        id: userId,
        full_name,
        email,
        role: role || 'Traveler',
        status: status || 'Active',
        phone: phone || ''
      })
      .select();

    if (error) throw error;
    res.status(201).json({ message: 'User created successfully!', data: data[0] });
  } catch (error) {
    console.error(`[POST] Error adding user: ${error.message}`);
    res.status(400).json({ error: error.message });
  }
});

// API route to add a new gig to the Supabase database
app.post('/api/add-gig', async (req, res) => {
  try {
    const { title, price, description, category, location, image, partner_id, vendor_name } = req.body;
    
    console.log(`[POST] Adding new gig for partner_id: ${partner_id}`);

    const { data, error } = await supabase
      .from('gigs')
      .insert([{ 
        title, 
        price, 
        description, 
        category, 
        location, 
        image,
        partner_id, // Save the real UUID
        vendor: vendor_name || 'Nuwan Perera',
        vendor_img: 'https://kafwkemqimbyxsarnhdi.supabase.co/storage/v1/object/public/Gig%20Images/traveler1.png',
        level: 'Top Rated',
        vendor_since: '2024',
        rating: 0,
        reviews_count: 0,
        is_active: true
      }])
      .select();

    if (error) throw error;
    res.status(200).json({ message: 'Gig added successfully!', data });
  } catch (error) {
    console.error(`[POST] Error: ${error.message}`);
    res.status(400).json({ error: error.message });
  }
});

// --- UPDATE a gig ---
app.put('/api/gigs/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const updateData = req.body;

    const { data, error } = await supabase
      .from('gigs')
      .update(updateData)
      .eq('id', id);

    if (error) throw error;
    res.status(200).json({ message: 'Gig updated successfully!', data });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// --- DELETE a gig ---
app.delete('/api/gigs/:id', async (req, res) => {
  try {
    const { id } = req.params;
    console.log(`[DELETE] Attempting to delete gig with ID: ${id}`);

    const { data, error, count } = await supabase
      .from('gigs')
      .delete({ count: 'exact' })
      .eq('id', id);

    if (error) throw error;

    console.log(`[DELETE] Rows deleted: ${count}`);
    
    if (count === 0) {
      return res.status(404).json({ message: 'Gig not found in database.', id });
    }

    res.status(200).json({ message: 'Gig deleted successfully!', count });
  } catch (error) {
    console.error(`[DELETE] Error: ${error.message}`);
    res.status(400).json({ error: error.message });
  }
});

// Define the port and start listening for requests
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});