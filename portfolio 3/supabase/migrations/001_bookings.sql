-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.

create table public.bookings (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  name       text not null check (char_length(name) between 2 and 80),
  email      text not null check (char_length(email) <= 254
                                  and email ~ '^[^@\s]+@[^@\s]+\.[^@\s]{2,}$'),
  idea       text not null check (char_length(idea) between 10 and 1500),
  timeline   text not null check (char_length(timeline) <= 40),
  budget     text not null check (char_length(budget) <= 40),
  slot_start timestamptz not null,
  status     text not null default 'booked'
             check (status in ('booked', 'done', 'cancelled'))
);

-- Two people can never hold the same time, even if they click together.
create unique index bookings_one_per_slot
  on public.bookings (slot_start) where status <> 'cancelled';

-- Visitors cannot read, edit or delete rows. RLS is on with no policies,
-- and table privileges are removed as a second lock.
alter table public.bookings enable row level security;
revoke all on public.bookings from anon, authenticated;

create function public.booked_slots()
returns setof timestamptz
language sql stable security definer set search_path = ''
as $$
  select slot_start from public.bookings
  where status <> 'cancelled' and slot_start > now();
$$;

create function public.create_booking(
  p_name text, p_email text, p_idea text,
  p_timeline text, p_budget text, p_slot timestamptz)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
  host_time timestamp := p_slot at time zone 'Asia/Karachi';
begin
  -- Serialise bookings so the limits below cannot be raced.
  perform pg_advisory_xact_lock(hashtext('create_booking'));

  -- Keep in sync with lib/features/booking/domain/availability.dart
  if p_slot is null
     or p_slot < now() + interval '11 hours 55 minutes'
     or p_slot > now() + interval '30 days 5 minutes'
     or extract(isodow from host_time) = 7
     or host_time::time not in ('11:00', '12:00', '18:00', '18:30', '21:00')
  then
    raise exception 'INVALID';
  end if;

  if (select count(*) from public.bookings
      where lower(email) = lower(trim(p_email))
        and status = 'booked' and slot_start > now()) >= 2
     or (select count(*) from public.bookings
         where created_at > now() - interval '1 hour') >= 10
  then
    raise exception 'RATE_LIMITED';
  end if;

  begin
    insert into public.bookings (name, email, idea, timeline, budget, slot_start)
    values (trim(p_name), lower(trim(p_email)), trim(p_idea),
            p_timeline, p_budget, p_slot);
  exception
    when unique_violation then raise exception 'SLOT_TAKEN';
    when check_violation or not_null_violation then raise exception 'INVALID';
  end;
end;
$$;

revoke all on function public.booked_slots() from public;
revoke all on function public.create_booking(text, text, text, text, text, timestamptz) from public;
grant execute on function public.booked_slots() to anon;
grant execute on function public.create_booking(text, text, text, text, text, timestamptz) to anon;
