-- Phase 3: Conflict Detection, Validation Triggers, RPCs, and Row-Level Security (RLS)
-- Run in Supabase SQL Editor after 002_phase2_core_tables.sql and seed.sql.

-- 1. Atomic Double-Booking Guard (GIST Exclusion Constraint)
create extension if not exists btree_gist;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'no_overlapping_approved_reservations'
      and conrelid = 'public.reservations'::regclass
  ) then
    alter table public.reservations
      add constraint no_overlapping_approved_reservations
      exclude using gist (
        room_id with =,
        reservation_date with =,
        slot_range with &&
      )
      where (status = 'approved');
  end if;
end $$;

-- 2. Security Definer RPCs
create or replace function public.check_room_conflicts(
  p_room_id uuid,
  p_date date,
  p_start_minute int,
  p_end_minute int
)
returns table (
  conflict_source text,
  label text,
  start_minute int,
  end_minute int
)
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  v_day_of_week int;
begin
  if auth.role() = 'anon' then
    raise exception 'Authentication required.';
  end if;

  if p_start_minute < 0 or p_end_minute > 1440 or p_end_minute <= p_start_minute then
    raise exception 'Invalid time range: % to %.', p_start_minute, p_end_minute;
  end if;

  -- ISO weekday (1=Mon..7=Sun) mapped to class_schedules.day_of_week (0=Mon..6=Sun).
  v_day_of_week := extract(isodow from p_date)::int - 1;

  return query
  select
    'class_schedule'::text as conflict_source,
    (cs.subject || ' (' || cs.block || ')')::text as label,
    cs.start_minute,
    cs.end_minute
  from public.class_schedules cs
  where cs.room_id = p_room_id
    and cs.day_of_week = v_day_of_week
    and cs.start_minute < p_end_minute
    and cs.end_minute > p_start_minute

  union all

  select
    'reservation'::text as conflict_source,
    r.purpose::text as label,
    r.start_minute,
    r.end_minute
  from public.reservations r
  where r.room_id = p_room_id
    and r.reservation_date = p_date
    and r.status = 'approved'
    and r.slot_range && int4range(p_start_minute, p_end_minute, '[)')

  order by start_minute asc;
end;
$$;

create or replace function public.get_room_busy_slots(
  p_room_id uuid,
  p_date date
)
returns table (
  reservation_id uuid,
  room_id uuid,
  reservation_date date,
  start_minute int,
  end_minute int,
  purpose text,
  block text
)
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
begin
  if auth.role() = 'anon' then
    raise exception 'Authentication required.';
  end if;

  return query
  select
    r.id as reservation_id,
    r.room_id,
    r.reservation_date,
    r.start_minute,
    r.end_minute,
    r.purpose,
    r.block
  from public.reservations r
  where r.room_id = p_room_id
    and r.reservation_date = p_date
    and r.status = 'approved'
  order by r.start_minute asc;
end;
$$;

create or replace function public.decide_reservation(
  p_reservation_id uuid,
  p_status text,
  p_note text default null
)
returns public.reservations
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_res public.reservations;
  v_updated public.reservations;
  v_day_of_week int;
  v_clean_note text;
begin
  if not public.is_admin() then
    raise exception 'Administrator privileges required.';
  end if;

  if p_status not in ('approved', 'rejected') then
    raise exception 'Invalid decision status: %. Must be approved or rejected.', p_status;
  end if;

  select *
  into v_res
  from public.reservations
  where id = p_reservation_id
  for update;

  if not found then
    raise exception 'Reservation not found.';
  end if;

  if v_res.status <> 'pending' then
    raise exception 'Only pending reservations can be decided.';
  end if;

  v_clean_note := nullif(trim(coalesce(p_note, '')), '');

  if p_status = 'approved' then
    v_day_of_week := extract(isodow from v_res.reservation_date)::int - 1;

    if exists (
      select 1
      from public.class_schedules cs
      where cs.room_id = v_res.room_id
        and cs.day_of_week = v_day_of_week
        and cs.start_minute < v_res.end_minute
        and cs.end_minute > v_res.start_minute
    ) then
      raise exception 'Scheduling conflict: overlaps with a recurring class schedule.';
    end if;

    begin
      update public.reservations
      set
        status = 'approved',
        decision_note = v_clean_note,
        decided_by = auth.uid(),
        decided_at = now()
      where id = p_reservation_id
      returning * into v_updated;
    exception
      when exclusion_violation then
        raise exception 'Scheduling conflict: another approved reservation already occupies this room and time slot.';
    end;
  else
    update public.reservations
    set
      status = 'rejected',
      decision_note = v_clean_note,
      decided_by = auth.uid(),
      decided_at = now()
    where id = p_reservation_id
    returning * into v_updated;
  end if;

  return v_updated;
end;
$$;

-- 3. Capacity, Active Room, and Submit-Time Conflict Trigger
create or replace function public.validate_reservation_write()
returns trigger
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_capacity int;
  v_is_active boolean;
begin
  select capacity, is_active
  into v_capacity, v_is_active
  from public.rooms
  where id = new.room_id;

  if not found then
    raise exception 'Selected room is not available for reservation.';
  end if;

  -- Allow admins to reject pending requests even if room capacity/status changed later.
  if new.status <> 'rejected' then
    if not v_is_active then
      raise exception 'Selected room is not available for reservation.';
    end if;

    if new.participants > v_capacity then
      raise exception 'Participants (%) exceed room capacity (%).', new.participants, v_capacity;
    end if;
  end if;

  if tg_op = 'INSERT' and auth.role() = 'authenticated' then
    if exists (
      select 1
      from public.check_room_conflicts(
        new.room_id,
        new.reservation_date,
        new.start_minute,
        new.end_minute
      )
    ) then
      raise exception 'Scheduling conflict: room is already occupied during this time slot.';
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists reservations_validate_write on public.reservations;
create trigger reservations_validate_write
  before insert or update on public.reservations
  for each row
  execute function public.validate_reservation_write();

-- 4. Row-Level Security (RLS) Policies
alter table public.rooms enable row level security;
alter table public.class_schedules enable row level security;
alter table public.reservations enable row level security;

-- Rooms policies
drop policy if exists "Authenticated users can view rooms" on public.rooms;
create policy "Authenticated users can view rooms"
  on public.rooms
  for select
  using (auth.role() = 'authenticated');

drop policy if exists "Admins can insert rooms" on public.rooms;
create policy "Admins can insert rooms"
  on public.rooms
  for insert
  with check (public.is_admin());

drop policy if exists "Admins can update rooms" on public.rooms;
create policy "Admins can update rooms"
  on public.rooms
  for update
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Admins can delete rooms" on public.rooms;
create policy "Admins can delete rooms"
  on public.rooms
  for delete
  using (public.is_admin());

-- Class schedules policies
drop policy if exists "Authenticated users can view class schedules" on public.class_schedules;
create policy "Authenticated users can view class schedules"
  on public.class_schedules
  for select
  using (auth.role() = 'authenticated');

drop policy if exists "Admins can insert class schedules" on public.class_schedules;
create policy "Admins can insert class schedules"
  on public.class_schedules
  for insert
  with check (public.is_admin());

drop policy if exists "Admins can update class schedules" on public.class_schedules;
create policy "Admins can update class schedules"
  on public.class_schedules
  for update
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Admins can delete class schedules" on public.class_schedules;
create policy "Admins can delete class schedules"
  on public.class_schedules
  for delete
  using (public.is_admin());

-- Reservations policies (no direct client update/delete; decisions use decide_reservation RPC)
drop policy if exists "Requesters view own reservations or admins view all" on public.reservations;
create policy "Requesters view own reservations or admins view all"
  on public.reservations
  for select
  using (requester_id = auth.uid() or public.is_admin());

drop policy if exists "Students and faculty can submit pending reservations" on public.reservations;
create policy "Students and faculty can submit pending reservations"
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
        and role in ('student', 'faculty')
    )
  );

-- 5. Table and RPC Privileges
revoke all on table public.rooms, public.class_schedules, public.reservations from anon;

grant select, insert, update, delete on table public.rooms to authenticated;
grant select, insert, update, delete on table public.class_schedules to authenticated;
grant select, insert on table public.reservations to authenticated;

revoke all on function public.check_room_conflicts(uuid, date, int, int) from public;
grant execute on function public.check_room_conflicts(uuid, date, int, int) to authenticated;

revoke all on function public.get_room_busy_slots(uuid, date) from public;
grant execute on function public.get_room_busy_slots(uuid, date) to authenticated;

revoke all on function public.decide_reservation(uuid, text, text) from public;
grant execute on function public.decide_reservation(uuid, text, text) to authenticated;

-- 6. Realtime Publication
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1
       from pg_publication_tables
       where pubname = 'supabase_realtime'
         and schemaname = 'public'
         and tablename = 'reservations'
     ) then
    alter publication supabase_realtime add table public.reservations;
  end if;
end $$;
