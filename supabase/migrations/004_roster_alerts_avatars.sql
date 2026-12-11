-- Phase 4: Enrollment roster, admin-locked blocks, DB-backed alerts, profile pictures,
-- and faculty-only room reservations.
-- Run in Supabase SQL Editor AFTER 001, 002 and 003.

-- ---------------------------------------------------------------------------
-- 0. Helpers
-- ---------------------------------------------------------------------------
create or replace function public.norm_text(t text)
returns text
language sql
immutable
as $$
  select lower(regexp_replace(trim(coalesce(t, '')), '\s+', ' ', 'g'));
$$;

-- ---------------------------------------------------------------------------
-- 1. Profiles: year level + avatar
-- ---------------------------------------------------------------------------
alter table public.profiles
  add column if not exists year_level int check (year_level between 1 and 4);

alter table public.profiles
  add column if not exists avatar_url text;

-- ---------------------------------------------------------------------------
-- 2. Enrollment roster (admin-managed). This is the source of truth for
--    which program / year / block a student belongs to.
-- ---------------------------------------------------------------------------
create table if not exists public.student_roster (
  id uuid primary key default gen_random_uuid(),
  sr_code text not null check (length(trim(sr_code)) > 0),
  full_name text not null check (length(trim(full_name)) > 0),
  program text not null,
  year_level int not null check (year_level between 1 and 4),
  block text not null check (length(trim(block)) > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists student_roster_sr_code_key
  on public.student_roster (public.norm_text(sr_code));

create index if not exists idx_student_roster_block
  on public.student_roster (block);

drop trigger if exists student_roster_set_updated_at on public.student_roster;
create trigger student_roster_set_updated_at
  before update on public.student_roster
  for each row
  execute function public.set_updated_at();

alter table public.student_roster enable row level security;

drop policy if exists "Admins manage roster" on public.student_roster;
create policy "Admins manage roster"
  on public.student_roster
  for all
  using (public.is_admin())
  with check (public.is_admin());

revoke all on table public.student_roster from anon;
grant select, insert, update, delete on table public.student_roster to authenticated;

-- ---------------------------------------------------------------------------
-- 3. Copy roster data onto a student's profile (matches SR-code AND full name).
--    Internal: only called by the functions below.
-- ---------------------------------------------------------------------------
create or replace function public.apply_roster_to_profile(p_user_id uuid)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_profile public.profiles%rowtype;
  v_roster public.student_roster%rowtype;
begin
  select * into v_profile
  from public.profiles
  where id = p_user_id and role = 'student';

  if not found or v_profile.school_id is null then
    return false;
  end if;

  select * into v_roster
  from public.student_roster
  where public.norm_text(sr_code) = public.norm_text(v_profile.school_id)
    and public.norm_text(full_name) = public.norm_text(v_profile.full_name);

  if not found then
    return false;
  end if;

  perform set_config('roam.enrollment_write', 'on', true);
  update public.profiles
  set program = v_roster.program,
      year_level = v_roster.year_level,
      block = v_roster.block
  where id = p_user_id;
  perform set_config('roam.enrollment_write', 'off', true);

  return true;
end;
$$;

revoke all on function public.apply_roster_to_profile(uuid) from public, anon, authenticated;

-- Student taps "Check again" (or saves a corrected name / SR-code) -> re-run the match.
create or replace function public.sync_my_enrollment()
returns boolean
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    return false;
  end if;
  return public.apply_roster_to_profile(auth.uid());
end;
$$;

revoke all on function public.sync_my_enrollment() from public, anon;
grant execute on function public.sync_my_enrollment() to authenticated;

-- ---------------------------------------------------------------------------
-- 4. Sign-up: never trust a client-sent block. Assign from the roster only.
-- ---------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (
    id, full_name, school_id, email, role, program, contact
  )
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'school_id', '')), ''),
    coalesce(new.email, ''),
    'student',
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'program', '')), ''),
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'contact', '')), '')
  )
  on conflict (id) do nothing;

  perform public.apply_roster_to_profile(new.id);

  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- 5. Lock block / year level (always) and program / SR-code (once enrolled)
--    for non-admins. Role escalation stays blocked as before.
-- ---------------------------------------------------------------------------
create or replace function public.prevent_role_self_escalation()
returns trigger
language plpgsql
as $$
declare
  v_enrollment_write boolean :=
    coalesce(current_setting('roam.enrollment_write', true), 'off') = 'on';
begin
  new.updated_at := now();

  if new.role is distinct from old.role and auth.role() = 'authenticated' then
    raise exception 'Role cannot be changed by user';
  end if;

  if auth.uid() is not null
     and not v_enrollment_write
     and not public.is_admin() then

    if new.block is distinct from old.block
       or new.year_level is distinct from old.year_level then
      raise exception 'Your block is assigned by the admin and cannot be changed.';
    end if;

    if old.block is not null
       and (new.program is distinct from old.program
            or new.school_id is distinct from old.school_id) then
      raise exception 'Your program and SR-code are assigned by the admin.';
    end if;
  end if;

  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- 6. Admin edits the roster -> matching student profiles follow automatically
-- ---------------------------------------------------------------------------
create or replace function public.sync_roster_to_profiles()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform set_config('roam.enrollment_write', 'on', true);

  if tg_op = 'DELETE' then
    update public.profiles
    set block = null, year_level = null
    where role = 'student'
      and public.norm_text(school_id) = public.norm_text(old.sr_code);
    perform set_config('roam.enrollment_write', 'off', true);
    return old;
  end if;

  if tg_op = 'UPDATE'
     and public.norm_text(old.sr_code) <> public.norm_text(new.sr_code) then
    update public.profiles
    set block = null, year_level = null
    where role = 'student'
      and public.norm_text(school_id) = public.norm_text(old.sr_code);
  end if;

  update public.profiles
  set program = new.program,
      year_level = new.year_level,
      block = new.block
  where role = 'student'
    and public.norm_text(school_id) = public.norm_text(new.sr_code);

  perform set_config('roam.enrollment_write', 'off', true);
  return new;
end;
$$;

drop trigger if exists student_roster_sync_profiles on public.student_roster;
create trigger student_roster_sync_profiles
  after insert or update or delete on public.student_roster
  for each row
  execute function public.sync_roster_to_profiles();

-- Which SR-codes already have an account? (admin Students tab)
create or replace function public.registered_sr_codes()
returns table (sr_code text)
language sql
stable
security definer
set search_path = public
as $$
  select school_id
  from public.profiles
  where role = 'student'
    and school_id is not null
    and public.is_admin();
$$;

revoke all on function public.registered_sr_codes() from public, anon;
grant execute on function public.registered_sr_codes() to authenticated;

-- ---------------------------------------------------------------------------
-- 7. Alerts / announcements (per block) with per-user read state
-- ---------------------------------------------------------------------------
create or replace function public.my_block()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select block from public.profiles where id = auth.uid();
$$;

revoke all on function public.my_block() from public, anon;
grant execute on function public.my_block() to authenticated;

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null check (length(trim(title)) > 0),
  subject text not null default '',
  subtitle text not null default '',
  details text not null default '',
  target_block text,  -- null = every student; otherwise only that block
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists idx_announcements_block_created
  on public.announcements (target_block, created_at desc);

create table if not exists public.announcement_reads (
  announcement_id uuid not null references public.announcements(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade default auth.uid(),
  read_at timestamptz not null default now(),
  primary key (announcement_id, user_id)
);

alter table public.announcements enable row level security;
alter table public.announcement_reads enable row level security;

drop policy if exists "Users see announcements for their block" on public.announcements;
create policy "Users see announcements for their block"
  on public.announcements
  for select
  using (
    public.is_admin()
    or target_block is null
    or public.norm_text(target_block) = public.norm_text(public.my_block())
  );

drop policy if exists "Admins insert announcements" on public.announcements;
create policy "Admins insert announcements"
  on public.announcements for insert
  with check (public.is_admin());

drop policy if exists "Admins update announcements" on public.announcements;
create policy "Admins update announcements"
  on public.announcements for update
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Admins delete announcements" on public.announcements;
create policy "Admins delete announcements"
  on public.announcements for delete
  using (public.is_admin());

drop policy if exists "Users read own read-state" on public.announcement_reads;
create policy "Users read own read-state"
  on public.announcement_reads for select
  using (user_id = auth.uid());

drop policy if exists "Users mark own announcements read" on public.announcement_reads;
create policy "Users mark own announcements read"
  on public.announcement_reads for insert
  with check (user_id = auth.uid());

drop policy if exists "Users clear own read-state" on public.announcement_reads;
create policy "Users clear own read-state"
  on public.announcement_reads for delete
  using (user_id = auth.uid());

revoke all on table public.announcements, public.announcement_reads from anon;
grant select, insert, update, delete on table public.announcements to authenticated;
grant select, insert, delete on table public.announcement_reads to authenticated;

-- ---------------------------------------------------------------------------
-- 8. Profile pictures (Supabase Storage bucket "avatars")
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

drop policy if exists "Avatars are publicly readable" on storage.objects;
create policy "Avatars are publicly readable"
  on storage.objects for select
  using (bucket_id = 'avatars');

drop policy if exists "Users upload own avatar" on storage.objects;
create policy "Users upload own avatar"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users update own avatar" on storage.objects;
create policy "Users update own avatar"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users delete own avatar" on storage.objects;
create policy "Users delete own avatar"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- ---------------------------------------------------------------------------
-- 9. Room reservations are FACULTY ONLY (students can no longer submit)
-- ---------------------------------------------------------------------------
drop policy if exists "Students and faculty can submit pending reservations" on public.reservations;
drop policy if exists "Faculty can submit pending reservations" on public.reservations;
create policy "Faculty can submit pending reservations"
  on public.reservations
  for insert
  with check (
    requester_id = auth.uid()
    and status = 'pending'
    and decided_by is null
    and decided_at is null
    and exists (
      select 1
      from public.profiles
      where id = auth.uid()
        and role = 'faculty'
    )
  );

-- ---------------------------------------------------------------------------
-- 10. One-time backfill: existing student accounts get matched to the roster
--     (run seed_roster.sql first so the roster has rows, then re-run this).
-- ---------------------------------------------------------------------------
do $$
declare
  r record;
begin
  for r in select id from public.profiles where role = 'student' loop
    perform public.apply_roster_to_profile(r.id);
  end loop;
end $$;

-- Students who are NOT in the roster no longer keep a self-chosen block.
update public.profiles p
set block = null, year_level = null
where p.role = 'student'
  and not exists (
    select 1
    from public.student_roster r
    where public.norm_text(r.sr_code) = public.norm_text(p.school_id)
  );
