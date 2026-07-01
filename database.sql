-- ==========================================
-- JOINT SAVINGS TRACKER - DATABASE SCHEMA
-- ==========================================
-- Paste this entire SQL script into the SQL Editor in your Supabase dashboard (https://supabase.com).

-- 1. Enable UUID Extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Create PROFILES Table (Extends Supabase auth.users)
CREATE TABLE public.profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    email TEXT NOT NULL,
    full_name TEXT NOT NULL,
    avatar_url TEXT,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 3. Create SAVING_GROUPS Table
CREATE TABLE public.saving_groups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    target_amount NUMERIC(15, 2) NOT NULL CHECK (target_amount > 0),
    current_amount NUMERIC(15, 2) DEFAULT 0.00 NOT NULL CHECK (current_amount >= 0),
    start_date DATE DEFAULT CURRENT_DATE NOT NULL,
    target_date DATE NOT NULL,
    created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    invite_code TEXT UNIQUE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    CONSTRAINT target_date_after_start CHECK (target_date >= start_date)
);

-- 4. Create GROUP_MEMBERS Table
CREATE TABLE public.group_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.saving_groups(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    email TEXT NOT NULL,
    full_name TEXT NOT NULL,
    avatar_url TEXT,
    role TEXT DEFAULT 'member' CHECK (role IN ('owner', 'member')) NOT NULL,
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    UNIQUE (group_id, user_id)
);

-- 5. Create TRANSACTIONS Table
CREATE TABLE public.transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.saving_groups(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    user_name TEXT NOT NULL,
    user_avatar TEXT,
    amount NUMERIC(15, 2) NOT NULL CHECK (amount > 0),
    type TEXT CHECK (type IN ('deposit', 'withdrawal')) NOT NULL,
    category TEXT NOT NULL,
    note TEXT,
    transaction_date DATE NOT NULL,
    attachment_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 6. Create USER_BADGES Table
CREATE TABLE public.user_badges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    group_id UUID REFERENCES public.saving_groups(id) ON DELETE CASCADE NOT NULL,
    achievement_id TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    badge_icon TEXT NOT NULL,
    earned_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    UNIQUE (user_id, group_id, achievement_id)
);

-- 7. Create NOTIFICATIONS Table
CREATE TABLE public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT DEFAULT 'info' CHECK (type IN ('info', 'success', 'alert', 'achievement')) NOT NULL,
    is_read BOOLEAN DEFAULT FALSE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 8. Create ACTIVITY_LOGS Table
CREATE TABLE public.activity_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.saving_groups(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    user_name TEXT NOT NULL,
    action_type TEXT NOT NULL,
    description TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);


-- ==========================================
-- INDEXES FOR MAXIMUM QUERY PERFORMANCE
-- ==========================================
CREATE INDEX idx_group_members_user ON public.group_members(user_id);
CREATE INDEX idx_group_members_group ON public.group_members(group_id);
CREATE INDEX idx_transactions_group ON public.transactions(group_id);
CREATE INDEX idx_transactions_date ON public.transactions(transaction_date DESC);
CREATE INDEX idx_badges_user_group ON public.user_badges(user_id, group_id);
CREATE INDEX idx_notifications_user_unread ON public.notifications(user_id) WHERE is_read = FALSE;
CREATE INDEX idx_activity_logs_group ON public.activity_logs(group_id);


-- ==========================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ==========================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saving_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;

-- 1. Profiles Policies
CREATE POLICY "Public profiles are viewable by anyone authenticated" 
    ON public.profiles FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Users can update their own profile" 
    ON public.profiles FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile" 
    ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);

-- 2. Saving Groups Policies (Only members of the group can view/update)
-- ==========================================
-- SECURITY DEFINER HELPERS (Recursion Safe)
-- ==========================================
CREATE OR REPLACE FUNCTION public.is_group_member(group_id uuid, user_id uuid)
RETURNS boolean
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.group_members gm
    WHERE gm.group_id = is_group_member.group_id 
      AND gm.user_id = is_group_member.user_id
  );
$$ LANGUAGE sql;

CREATE OR REPLACE FUNCTION public.is_group_owner(group_id uuid, user_id uuid)
RETURNS boolean
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.group_members gm
    WHERE gm.group_id = is_group_owner.group_id 
      AND gm.user_id = is_group_owner.user_id 
      AND gm.role = 'owner'
  );
$$ LANGUAGE sql;

CREATE POLICY "Group members can view their savings groups" 
    ON public.saving_groups FOR SELECT 
    USING (public.is_group_member(id, auth.uid()));

CREATE POLICY "Group members can update their savings groups" 
    ON public.saving_groups FOR UPDATE 
    USING (public.is_group_member(id, auth.uid()));

CREATE POLICY "Authenticated users can create saving groups"
    ON public.saving_groups FOR INSERT
    WITH CHECK (auth.uid() = created_by);

-- 3. Group Members Policies
CREATE POLICY "Members of group can view other members" 
    ON public.group_members FOR SELECT 
    USING (public.is_group_member(group_id, auth.uid()));

CREATE POLICY "Allow join group to anyone authenticated"
    ON public.group_members FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Owners can remove members, members can leave"
    ON public.group_members FOR DELETE
    USING (
        auth.uid() = user_id OR 
        public.is_group_owner(group_id, auth.uid())
    );

-- 4. Transactions Policies
CREATE POLICY "Members can view group transactions" 
    ON public.transactions FOR SELECT 
    USING (public.is_group_member(group_id, auth.uid()));

CREATE POLICY "Members can insert transactions into their groups" 
    ON public.transactions FOR INSERT 
    WITH CHECK (
        auth.uid() = user_id AND
        public.is_group_member(group_id, auth.uid())
    );

CREATE POLICY "Members can delete their own transactions" 
    ON public.transactions FOR DELETE 
    USING (auth.uid() = user_id);

-- 5. User Badges Policies
CREATE POLICY "Users can view their earned badges" 
    ON public.user_badges FOR SELECT 
    USING (auth.uid() = user_id);

CREATE POLICY "Allow server-side/auth insertion of badges"
    ON public.user_badges FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- 6. Notifications Policies
CREATE POLICY "Users can view their own notifications" 
    ON public.notifications FOR SELECT 
    USING (auth.uid() = user_id);

CREATE POLICY "Users can update their own notifications" 
    ON public.notifications FOR UPDATE 
    USING (auth.uid() = user_id);

-- 7. Activity Logs Policies
CREATE POLICY "Group members can view activity logs" 
    ON public.activity_logs FOR SELECT 
    USING (public.is_group_member(group_id, auth.uid()));

CREATE POLICY "Allow log insertions for group members"
    ON public.activity_logs FOR INSERT
    WITH CHECK (public.is_group_member(group_id, auth.uid()));


-- ==========================================
-- AUTOMATIC PROFILE PROVISIONING TRIGGER
-- ==========================================
-- This function automatically creates a profile record when a user signs up on Supabase Auth.

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, avatar_url)
    VALUES (
        new.id,
        new.email,
        COALESCE(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
        COALESCE(
            new.raw_user_meta_data->>'avatar_url', 
            'https://api.dicebear.com/7.x/adventurer/svg?seed=' || encode(digest(new.email, 'sha256'), 'hex')
        )
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


-- ==========================================
-- STORAGE BUCKETS SETUP
-- ==========================================
-- Run these statements to set up storage buckets and policies for profile avatars and attachment uploads

-- Insert into storage.buckets (Uncomment if needed, usually done in dashboard)
-- INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', true);

-- Storage security policies for 'avatars' bucket
-- CREATE POLICY "Avatar public access" ON storage.objects FOR SELECT USING (bucket_id = 'avatars');
-- CREATE POLICY "Avatar owner upload" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = owner::text);
-- CREATE POLICY "Avatar owner delete" ON storage.objects FOR DELETE USING (bucket_id = 'avatars' AND auth.uid()::text = owner::text);
