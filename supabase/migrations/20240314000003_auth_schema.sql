-- Auth schema: profiles and RLS policies
-- Profiles extend Supabase Auth users
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT,
  full_name TEXT,
  organization_id UUID REFERENCES public.organizations(id) ON DELETE SET NULL,
  role TEXT NOT NULL DEFAULT 'viewer' CHECK (role IN ('admin', 'regulator', 'operator', 'viewer')),
  district TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Enable RLS on all tables
ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.air_quality_readings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.compliance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Profiles: users can read/update own profile
CREATE POLICY "Users can view own profile" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Public data: allow read for authenticated users
CREATE POLICY "Authenticated read organizations" ON public.organizations
  FOR SELECT TO authenticated USING (true);

CREATE POLICY "Authenticated read locations" ON public.locations
  FOR SELECT TO authenticated USING (true);

CREATE POLICY "Authenticated read air_quality" ON public.air_quality_readings
  FOR SELECT TO authenticated USING (true);

CREATE POLICY "Authenticated read compliance" ON public.compliance_records
  FOR SELECT TO authenticated USING (true);

CREATE POLICY "Authenticated read alerts" ON public.alerts
  FOR SELECT TO authenticated USING (true);

-- Admin/regulator: full access (add based on role in application layer or use custom claims)
CREATE POLICY "Service role full access organizations" ON public.organizations
  FOR ALL TO service_role USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access locations" ON public.locations
  FOR ALL TO service_role USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access air_quality" ON public.air_quality_readings
  FOR ALL TO service_role USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access compliance" ON public.compliance_records
  FOR ALL TO service_role USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access alerts" ON public.alerts
  FOR ALL TO service_role USING (true) WITH CHECK (true);

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', split_part(NEW.email, '@', 1))
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
