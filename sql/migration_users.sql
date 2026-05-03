-- Update public.users table to support User Management features
-- 1. Add status and phone columns
ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS status text CHECK (status IN ('Active', 'Suspended')) DEFAULT 'Active',
ADD COLUMN IF NOT EXISTS phone text;

-- 2. Drop existing role constraint and add a new one that includes 'Admin'
DO $$ 
BEGIN 
    BEGIN
        ALTER TABLE public.users DROP CONSTRAINT users_role_check;
    EXCEPTION
        WHEN undefined_object THEN
            -- Constraint already dropped or doesn't exist
    END;
END $$;

ALTER TABLE public.users 
ADD CONSTRAINT users_role_check 
CHECK (role IN ('Admin', 'Partner', 'Traveler'));

-- 3. Update RLS (optional, depends on if admins need to see everything)
-- If admins need to fetch ALL users, they might need a service role or a specific policy.
-- For simplicity, let's assume the backend uses the service role to fetch all users.
