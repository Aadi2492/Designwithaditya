-- Aditya Designs starter CRM schema. Run in Supabase SQL Editor.
-- Public visitors can submit enquiries; only admin users can read/manage them.
create extension if not exists pgcrypto;

create table if not exists public.leads (
 id uuid primary key default gen_random_uuid(), name text not null, business_name text,
 email text not null, phone text, service text, budget text, brief text not null,
 status text not null default 'new' check (status in ('new','contacted','qualified','quoted','won','lost','archived')),
 source text not null default 'website', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.bookings (
 id uuid primary key default gen_random_uuid(), name text not null, email text not null, phone text,
 meeting_at timestamptz not null, meeting_type text not null default 'discovery call', notes text,
 status text not null default 'requested' check (status in ('requested','confirmed','completed','cancelled')),
 created_at timestamptz not null default now()
);
create table if not exists public.portfolio_projects (
 id uuid primary key default gen_random_uuid(), title text not null, category text not null,
 summary text, cover_image_url text, project_url text, is_published boolean not null default false,
 sort_order integer not null default 0, created_at timestamptz not null default now()
);
create table if not exists public.testimonials (
 id uuid primary key default gen_random_uuid(), client_name text not null, company text,
 quote text not null, is_published boolean not null default false, created_at timestamptz not null default now()
);
create table if not exists public.career_applications (
 id uuid primary key default gen_random_uuid(), applicant_name text not null, email text not null,
 phone text, role text, portfolio_url text, message text,
 status text not null default 'new' check (status in ('new','reviewing','shortlisted','rejected','hired')),
 created_at timestamptz not null default now()
);

create index if not exists leads_created_at_idx on public.leads(created_at desc);
create index if not exists leads_status_idx on public.leads(status);
create index if not exists bookings_meeting_at_idx on public.bookings(meeting_at);
create index if not exists portfolio_published_idx on public.portfolio_projects(is_published, sort_order);

alter table public.leads enable row level security;
alter table public.bookings enable row level security;
alter table public.portfolio_projects enable row level security;
alter table public.testimonials enable row level security;
alter table public.career_applications enable row level security;

revoke all on table public.leads, public.bookings, public.portfolio_projects, public.testimonials, public.career_applications from anon, authenticated;
grant insert on table public.leads, public.bookings, public.career_applications to anon, authenticated;
grant select on table public.portfolio_projects, public.testimonials to anon, authenticated;
grant select, insert, update, delete on table public.leads, public.bookings, public.portfolio_projects, public.testimonials, public.career_applications to authenticated;

drop policy if exists "Public can submit website leads" on public.leads;
create policy "Public can submit website leads" on public.leads for insert to anon, authenticated
with check (length(trim(name)) between 1 and 120 and length(trim(email)) between 5 and 254 and length(trim(brief)) between 5 and 5000);
drop policy if exists "Public can request bookings" on public.bookings;
create policy "Public can request bookings" on public.bookings for insert to anon, authenticated
with check (length(trim(name)) between 1 and 120 and length(trim(email)) between 5 and 254);
drop policy if exists "Public can apply for careers" on public.career_applications;
create policy "Public can apply for careers" on public.career_applications for insert to anon, authenticated
with check (length(trim(applicant_name)) between 1 and 120 and length(trim(email)) between 5 and 254);
drop policy if exists "Public can read published projects" on public.portfolio_projects;
create policy "Public can read published projects" on public.portfolio_projects for select to anon, authenticated using (is_published = true);
drop policy if exists "Public can read published testimonials" on public.testimonials;
create policy "Public can read published testimonials" on public.testimonials for select to anon, authenticated using (is_published = true);

-- Authorization uses server-controlled app_metadata, never user-editable user_metadata.
-- Separate policies avoid overlapping permissive policies and cache JWT reads per statement.

-- Leads: public may submit; only admins may read or manage.
drop policy if exists "Public can submit website leads" on public.leads;
drop policy if exists "Admins manage leads" on public.leads;
drop policy if exists "Admins read leads" on public.leads;
drop policy if exists "Admins update leads" on public.leads;
drop policy if exists "Admins delete leads" on public.leads;
create policy "Public can submit website leads" on public.leads for insert to anon, authenticated
with check (length(trim(name)) between 1 and 120 and length(trim(email)) between 5 and 254 and length(trim(brief)) between 5 and 5000);
create policy "Admins read leads" on public.leads for select to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins update leads" on public.leads for update to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins delete leads" on public.leads for delete to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

-- Bookings: public may request; only admins may read or manage.
drop policy if exists "Public can request bookings" on public.bookings;
drop policy if exists "Admins manage bookings" on public.bookings;
drop policy if exists "Admins read bookings" on public.bookings;
drop policy if exists "Admins update bookings" on public.bookings;
drop policy if exists "Admins delete bookings" on public.bookings;
create policy "Public can request bookings" on public.bookings for insert to anon, authenticated
with check (length(trim(name)) between 1 and 120 and length(trim(email)) between 5 and 254);
create policy "Admins read bookings" on public.bookings for select to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins update bookings" on public.bookings for update to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins delete bookings" on public.bookings for delete to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

-- Portfolio: visitors read published projects; admins can manage all projects.
drop policy if exists "Public can read published projects" on public.portfolio_projects;
drop policy if exists "Admins manage projects" on public.portfolio_projects;
drop policy if exists "Admins read projects" on public.portfolio_projects;
drop policy if exists "Admins insert projects" on public.portfolio_projects;
drop policy if exists "Admins update projects" on public.portfolio_projects;
drop policy if exists "Admins delete projects" on public.portfolio_projects;
create policy "Public can read published projects" on public.portfolio_projects for select to anon, authenticated
using (is_published = true or (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin'));
create policy "Admins insert projects" on public.portfolio_projects for insert to authenticated
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins update projects" on public.portfolio_projects for update to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins delete projects" on public.portfolio_projects for delete to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

-- Testimonials: visitors read published quotes; admins can manage all testimonials.
drop policy if exists "Public can read published testimonials" on public.testimonials;
drop policy if exists "Admins manage testimonials" on public.testimonials;
drop policy if exists "Admins read testimonials" on public.testimonials;
drop policy if exists "Admins insert testimonials" on public.testimonials;
drop policy if exists "Admins update testimonials" on public.testimonials;
drop policy if exists "Admins delete testimonials" on public.testimonials;
create policy "Public can read published testimonials" on public.testimonials for select to anon, authenticated
using (is_published = true or (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin'));
create policy "Admins insert testimonials" on public.testimonials for insert to authenticated
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins update testimonials" on public.testimonials for update to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins delete testimonials" on public.testimonials for delete to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

-- Career applications: public may apply; only admins may read or manage.
drop policy if exists "Public can apply for careers" on public.career_applications;
drop policy if exists "Admins manage career applications" on public.career_applications;
drop policy if exists "Admins read career applications" on public.career_applications;
drop policy if exists "Admins update career applications" on public.career_applications;
drop policy if exists "Admins delete career applications" on public.career_applications;
create policy "Public can apply for careers" on public.career_applications for insert to anon, authenticated
with check (length(trim(applicant_name)) between 1 and 120 and length(trim(email)) between 5 and 254);
create policy "Admins read career applications" on public.career_applications for select to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins update career applications" on public.career_applications for update to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
create policy "Admins delete career applications" on public.career_applications for delete to authenticated
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
