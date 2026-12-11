-- Phase 1: Profiles, Role Security, and Auth Sync Trigger
-- Run in Supabase SQL Editor or via `supabase db push`.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  school_id text unique,
  email text not null,
  role text not null default 'student' check (role in ('student', 'faculty', 'admin')),
  program text,
  block text,
  contact text,
  office text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- Always default newly registered users to 'student'; never trust client metadata for role.
  insert into public.profiles (
    id,
    full_name,
    school_id,
    email,
    role,
    program,
    block,
    contact
  )
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'school_id', '')), ''),
    coalesce(new.email, ''),
    'student',
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'program', '')), ''),
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'block', '')), ''),
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'contact', '')), '')
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

create or replace function public.prevent_role_self_escalation()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();

  if new.role is distinct from old.role and auth.role() = 'authenticated' then
    raise exception 'Role cannot be changed by user';
  end if;

  return new;
end;
$$;

drop trigger if exists profiles_prevent_role_escalation on public.profiles;
create trigger profiles_prevent_role_escalation
  before update on public.profiles
  for each row
  execute function public.prevent_role_self_escalation();

alter table public.profiles enable row level security;

drop policy if exists "Users can view own profile or admin views all" on public.profiles;
create policy "Users can view own profile or admin views all"
  on public.profiles
  for select
  using (auth.uid() = id or public.is_admin());

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles
  for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

grant usage on schema public to authenticated;
grant select, update on table public.profiles to authenticated;
grant execute on function public.is_admin() to authenticated;

-- Promote faculty or admin accounts manually in Supabase SQL Editor after signup:
-- update public.profiles set role = 'faculty' where email = 'faculty@cics.edu.ph';
-- update public.profiles set role = 'admin', office = 'CICS Building' where email = 'admin@cics.edu.ph';

