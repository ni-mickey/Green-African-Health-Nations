-- Green African Health Nations
-- Run this script in the Supabase SQL Editor after creating a project.
-- Public visitors may read published content and submit applications.
-- Only authenticated staff with approved roles can manage organization data.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null default 'viewer' check (role in ('super_admin','administrator','programme_manager','editor','viewer')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.programmes (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text unique not null,
  summary text not null default '',
  description text not null default '',
  status text not null default 'published' check (status in ('draft','published','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text unique not null,
  county text not null default '',
  location text not null default '',
  programme_id uuid references public.programmes(id) on delete set null,
  summary text not null default '',
  description text not null default '',
  status text not null default 'proposed' check (status in ('proposed','active','completed','on_hold')),
  start_date date,
  end_date date,
  featured boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.news (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text unique not null,
  excerpt text not null default '',
  body text not null default '',
  cover_image text not null default '',
  status text not null default 'draft' check (status in ('draft','published','archived')),
  published_at timestamptz,
  author_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.impact_metrics (
  id uuid primary key default gen_random_uuid(),
  label text not null,
  value numeric not null default 0,
  unit text not null default '',
  reporting_period text not null default '',
  evidence_url text not null default '',
  verified boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.volunteer_applications (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  email text not null,
  phone text not null default '',
  county text not null default '',
  interests text not null default '',
  message text not null default '',
  status text not null default 'new' check (status in ('new','reviewing','accepted','declined')),
  created_at timestamptz not null default now()
);

create table if not exists public.partnership_applications (
  id uuid primary key default gen_random_uuid(),
  organization_name text not null,
  contact_name text not null,
  email text not null,
  partnership_type text not null default '',
  message text not null default '',
  status text not null default 'new' check (status in ('new','reviewing','approved','declined')),
  created_at timestamptz not null default now()
);

create table if not exists public.enquiries (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  email text not null,
  subject text not null default '',
  message text not null,
  status text not null default 'new' check (status in ('new','in_progress','resolved')),
  created_at timestamptz not null default now()
);

create table if not exists public.gallery_items (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  image_url text not null,
  category text not null default 'Community',
  status text not null default 'draft' check (status in ('draft','published')),
  created_at timestamptz not null default now()
);

create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  file_url text not null,
  document_type text not null default 'Report',
  is_public boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.current_staff_role()
returns text language sql stable security definer set search_path = public
as $$
  select role from public.profiles where id = auth.uid()
$$;

create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.profiles where id = auth.uid())
$$;

alter table public.profiles enable row level security;
alter table public.programmes enable row level security;
alter table public.projects enable row level security;
alter table public.news enable row level security;
alter table public.impact_metrics enable row level security;
alter table public.volunteer_applications enable row level security;
alter table public.partnership_applications enable row level security;
alter table public.enquiries enable row level security;
alter table public.gallery_items enable row level security;
alter table public.documents enable row level security;
alter table public.audit_logs enable row level security;

-- Profiles: staff can read profiles; only super admins/admins can manage roles.
create policy "Staff can read profiles" on public.profiles for select to authenticated using (public.is_staff());
create policy "Admins manage profiles" on public.profiles for all to authenticated
using (public.current_staff_role() in ('super_admin','administrator'))
with check (public.current_staff_role() in ('super_admin','administrator'));

-- Public reads only published programme, project and news content.
create policy "Public reads published programmes" on public.programmes for select to anon, authenticated using (status = 'published' or public.is_staff());
create policy "Staff manage programmes" on public.programmes for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Public reads active and completed projects" on public.projects for select to anon, authenticated using (status in ('active','completed') or public.is_staff());
create policy "Staff manage projects" on public.projects for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Public reads published news" on public.news for select to anon, authenticated using (status = 'published' or public.is_staff());
create policy "Staff manage news" on public.news for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Public reads verified impact metrics" on public.impact_metrics for select to anon, authenticated using (verified or public.is_staff());
create policy "Staff manage impact metrics" on public.impact_metrics for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Public reads published gallery" on public.gallery_items for select to anon, authenticated using (status = 'published' or public.is_staff());
create policy "Staff manage gallery" on public.gallery_items for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Public reads public documents" on public.documents for select to anon, authenticated using (is_public or public.is_staff());
create policy "Staff manage documents" on public.documents for all to authenticated using (public.is_staff()) with check (public.is_staff());

-- Public forms: insert only. No anonymous read, update or delete access.
create policy "Public submits volunteer applications" on public.volunteer_applications for insert to anon, authenticated with check (true);
create policy "Staff manage volunteer applications" on public.volunteer_applications for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Public submits partnership applications" on public.partnership_applications for insert to anon, authenticated with check (true);
create policy "Staff manage partnership applications" on public.partnership_applications for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Public submits enquiries" on public.enquiries for insert to anon, authenticated with check (true);
create policy "Staff manage enquiries" on public.enquiries for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Staff read audit logs" on public.audit_logs for select to authenticated using (public.is_staff());
create policy "Staff create audit logs" on public.audit_logs for insert to authenticated with check (public.is_staff());

-- Create the first profile securely after the first user signs up:
-- insert into public.profiles (id, full_name, role)
-- values ('AUTH_USER_UUID', 'Organization Administrator', 'super_admin');
-- Never expose the Supabase service-role key in the browser.
