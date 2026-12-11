-- Phase 2: Idempotent Sample CICS Building Data
-- Run in Supabase SQL Editor after 002_phase2_core_tables.sql.

-- 1. CICS Building Rooms (25 rooms across Floors 1-5)
insert into public.rooms (code, floor, capacity, room_type, equipment)
values
  ('CICS 101', 1, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 102', 1, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 103', 1, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 104', 1, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 105', 1, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 106', 1, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 201', 2, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 202', 2, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('LAB 1', 3, 40, 'Laboratory', array['40 Desktop PCs', 'Projector', 'Aircon', 'Whiteboard', 'LAN Internet']),
  ('LAB 2', 3, 40, 'Laboratory', array['40 Desktop PCs', 'Projector', 'Aircon', 'Whiteboard', 'LAN Internet']),
  ('LAB 3', 3, 40, 'Laboratory', array['40 Desktop PCs', 'Projector', 'Aircon', 'Whiteboard', 'LAN Internet']),
  ('LAB 4', 3, 40, 'Laboratory', array['40 Desktop PCs', 'Projector', 'Aircon', 'Whiteboard', 'LAN Internet']),
  ('LAB 5', 3, 40, 'Laboratory', array['40 Desktop PCs', 'Projector', 'Aircon', 'Whiteboard', 'LAN Internet']),
  ('LAB 6', 3, 40, 'Laboratory', array['40 Desktop PCs', 'Projector', 'Aircon', 'Whiteboard', 'LAN Internet']),
  ('CICS 401', 4, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('Physics Lab', 4, 40, 'Laboratory', array['Lab Benches', 'Oscilloscopes', 'Aircon', 'Whiteboard', 'Projector']),
  ('SMART Room', 4, 50, 'Facility', array['Smart Board', 'Audio System', 'Video Conferencing', 'Aircon']),
  ('EDL', 4, 50, 'Facility', array['Electronic Design Benches', 'Projector', 'Aircon', 'Whiteboard']),
  ('ITL', 4, 50, 'Facility', array['Workstations', 'Network Racks', 'Projector', 'Aircon']),
  ('CICS 501', 5, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 502', 5, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 503', 5, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 504', 5, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 505', 5, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs']),
  ('CICS 506', 5, 50, 'Lecture Room', array['Projector', 'Aircon', 'Whiteboard', '50 Armchairs'])
on conflict (code) do nothing;

-- 2. Recurring Class Schedules (day_of_week: 0 = Monday .. 6 = Sunday)
insert into public.class_schedules (
  room_id,
  subject,
  instructor,
  block,
  day_of_week,
  start_minute,
  end_minute
)
select
  r.id,
  s.subject,
  s.instructor,
  s.block,
  s.day_of_week,
  s.start_minute,
  s.end_minute
from (
  values
    ('CICS 401', 'IT 331 – Application Development', 'John Glenn Manalo', 'CS 3103', 0, 480, 570),
    ('CICS 401', 'IT 321 – Human-Computer Interaction', 'John Glenn Manalo', 'CS 3103', 0, 570, 600),
    ('LAB 2',    'IT 331 – Application Development', 'John Glenn Manalo', 'CS 3103', 1, 780, 960),
    ('CICS 401', 'GEd – The Contemporary World', 'Prof. Reyes', 'CS 3103', 2, 480, 570),
    ('CICS 401', 'IT 331 – Application Development', 'John Glenn Manalo', 'CS 3101', 0, 570, 600),
    ('LAB 1',    'CS 301 – Algorithms', 'Prof. Santos', 'CS 3101', 3, 600, 720),
    ('CICS 401', 'IT 321 – Human-Computer Interaction', 'John Glenn Manalo', 'IT 3201', 2, 570, 600),
    ('LAB 4',    'IT 220 – Networking', 'Prof. Cruz', 'IT 3201', 4, 840, 960)
) as s (room_code, subject, instructor, block, day_of_week, start_minute, end_minute)
join public.rooms r on r.code = s.room_code
on conflict (room_id, day_of_week, start_minute, end_minute, block) do nothing;

-- 3. Sample Reservations (pending, approved, rejected — admin-reviewed only)
do $$
declare
  v_requester_id uuid;
  v_admin_id uuid;
  v_lab3_id uuid;
  v_lab1_id uuid;
  v_lab4_id uuid;
begin
  select id into v_requester_id
  from public.profiles
  where role in ('faculty', 'student')
  order by case when role = 'faculty' then 0 else 1 end, created_at asc
  limit 1;

  if v_requester_id is null then
    raise notice 'Skipping sample reservations: no faculty or student profile exists yet.';
    return;
  end if;

  select id into v_admin_id
  from public.profiles
  where role = 'admin'
  order by created_at asc
  limit 1;

  select id into v_lab3_id from public.rooms where code = 'LAB 3';
  select id into v_lab1_id from public.rooms where code = 'LAB 1';
  select id into v_lab4_id from public.rooms where code = 'LAB 4';

  if exists (
    select 1
    from public.reservations
    where purpose in (
      'Consultation & Capstone Advising',
      'CS 3103 Group Project Lab',
      'Make-up Programming Session'
    )
  ) then
    raise notice 'Sample reservations already exist; skipping.';
    return;
  end if;

  insert into public.reservations (
    room_id,
    requester_id,
    reservation_date,
    start_minute,
    end_minute,
    block,
    participants,
    purpose,
    status,
    decision_note,
    decided_by,
    decided_at
  )
  values
    (
      v_lab3_id,
      v_requester_id,
      current_date + 2,
      780,
      900,
      'CS 3103',
      35,
      'Consultation & Capstone Advising',
      'pending',
      null,
      null,
      null
    ),
    (
      v_lab4_id,
      v_requester_id,
      current_date + 3,
      840,
      960,
      'CS 3103',
      38,
      'CS 3103 Group Project Lab',
      'approved',
      'Approved for capstone build sprint.',
      v_admin_id,
      case when v_admin_id is not null then now() else null end
    ),
    (
      v_lab1_id,
      v_requester_id,
      current_date + 4,
      600,
      720,
      'CS 3101',
      36,
      'Make-up Programming Session',
      'rejected',
      'Conflicts with scheduled CS 301 laboratory class.',
      v_admin_id,
      case when v_admin_id is not null then now() else null end
    );
end $$;
