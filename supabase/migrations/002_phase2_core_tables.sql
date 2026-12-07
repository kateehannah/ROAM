-- Phase 2: Core Tables for Rooms, Recurring Class Schedules, and Reservations
-- Run in Supabase SQL Editor after 001_phase1_profiles.sql.

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create table if not exists public.rooms (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  floor int not null check (floor between 1 and 5),
  capacity int not null check (capacity > 0),
  room_type text not null check (room_type in ('Lecture Room', 'Laboratory', 'Facility')),
  equipment text[] not null default '{}',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.class_schedules (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms(id) on delete cascade,
  subject text not null check (length(trim(subject)) > 0),
  instructor text not null check (length(trim(instructor)) > 0),
  block text not null check (length(trim(block)) > 0),
  day_of_week int not null check (day_of_week between 0 and 6),
  start_minute int not null,
  end_minute int not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (start_minute >= 0 and end_minute <= 1440 and end_minute > start_minute),
  unique (room_id, day_of_week, start_minute, end_minute, block)
);

create table if not exists public.reservations (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms(id) on delete restrict,
  requester_id uuid not null references public.profiles(id) on delete cascade,
  reservation_date date not null,
  start_minute int not null,
  end_minute int not null,
  slot_range int4range generated always as (int4range(start_minute, end_minute, '[)')) stored,
  block text,
  participants int not null check (participants > 0),
  purpose text not null check (length(trim(purpose)) > 0),
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  decision_note text,
  decided_by uuid references public.profiles(id) on delete set null,
  decided_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (start_minute >= 0 and end_minute <= 1440 and end_minute > start_minute)
);

drop trigger if exists rooms_set_updated_at on public.rooms;
create trigger rooms_set_updated_at
  before update on public.rooms
  for each row
  execute function public.set_updated_at();

drop trigger if exists class_schedules_set_updated_at on public.class_schedules;
create trigger class_schedules_set_updated_at
  before update on public.class_schedules
  for each row
  execute function public.set_updated_at();

drop trigger if exists reservations_set_updated_at on public.reservations;
create trigger reservations_set_updated_at
  before update on public.reservations
  for each row
  execute function public.set_updated_at();

create index if not exists idx_class_schedules_room_day
  on public.class_schedules (room_id, day_of_week);

create index if not exists idx_class_schedules_block_day
  on public.class_schedules (block, day_of_week);

create index if not exists idx_reservations_room_date_status
  on public.reservations (room_id, reservation_date, status);

create index if not exists idx_reservations_requester_created
  on public.reservations (requester_id, created_at desc);
