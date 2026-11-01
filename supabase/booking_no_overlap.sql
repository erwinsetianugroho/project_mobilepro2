-- Anti double-booking untuk tabel public.bookings.
-- Jalankan di Supabase Dashboard -> SQL Editor.
--
-- Constraint ini mencegah dua booking aktif (status selain 'dibatalkan')
-- pada lapangan dan tanggal yang sama memiliki jam yang tumpang tindih.
-- Booking bersebelahan, mis. 10:00-11:00 dan 11:00-12:00, tetap diizinkan.

set search_path = public, extensions;
create extension if not exists btree_gist;

-- Pastikan belum ada data lama yang tumpang tindih.
-- Jika script gagal karena bentrok, jalankan query ini untuk melihat detailnya:
-- select a.id as booking_a, b.id as booking_b, a.field_id, a.booking_date,
--        a.start_time as a_start, a.end_time as a_end,
--        b.start_time as b_start, b.end_time as b_end
-- from public.bookings a
-- join public.bookings b
--   on a.field_id = b.field_id
--  and a.booking_date = b.booking_date
--  and a.id < b.id
--  and a.status is distinct from 'dibatalkan'
--  and b.status is distinct from 'dibatalkan'
--  and a.start_time < b.end_time
--  and b.start_time < a.end_time;
do $$
declare
  conflict_count integer;
begin
  select count(*) into conflict_count
  from (
    select a.id
    from public.bookings a
    join public.bookings b
      on a.field_id = b.field_id
     and a.booking_date = b.booking_date
     and a.id < b.id
     and a.status is distinct from 'dibatalkan'
     and b.status is distinct from 'dibatalkan'
     and a.start_time < b.end_time
     and b.start_time < a.end_time
  ) conflicts;

  if conflict_count > 0 then
    raise exception
      'Ada % pasangan booking yang tumpang tindih. Batalkan atau ubah jadwalnya dulu, lalu jalankan ulang script ini.',
      conflict_count;
  end if;
end $$;

alter table public.bookings
  drop constraint if exists bookings_no_overlap;

alter table public.bookings
  add constraint bookings_no_overlap
  exclude using gist (
    (field_id::text) with =,
    booking_date with =,
    (tsrange(
      booking_date::timestamp + start_time::time,
      booking_date::timestamp + end_time::time,
      '[)'
    )) with &&
  )
  where (status is distinct from 'dibatalkan');

create index if not exists bookings_field_date_idx
  on public.bookings (field_id, booking_date);

-- RPC ketersediaan: hanya mengembalikan jam, bukan data pribadi pemesan.
-- security definer dipakai agar UI tetap bisa melihat slot terpakai
-- meskipun policy RLS tabel bookings membatasi SELECT ke booking sendiri.
create or replace function public.get_booked_slots(
  p_field_id text,
  p_booking_date text
)
returns table(start_time text, end_time text)
language sql
security definer
set search_path = public
as $$
  select b.start_time::text as start_time,
         b.end_time::text as end_time
  from public.bookings b
  where b.field_id::text = p_field_id
    and b.booking_date::date = p_booking_date::date
    and b.status is distinct from 'dibatalkan';
$$;

create or replace function public.get_booked_slots_range(
  p_field_id text,
  p_start_date text,
  p_end_date text
)
returns table(booking_date date, start_time text, end_time text)
language sql
security definer
set search_path = public
as $$
  select b.booking_date::date as booking_date,
         b.start_time::text as start_time,
         b.end_time::text as end_time
  from public.bookings b
  where b.field_id::text = p_field_id
    and b.booking_date::date between p_start_date::date and p_end_date::date
    and b.status is distinct from 'dibatalkan';
$$;

create or replace function public.has_booking_conflict(
  p_field_id text,
  p_booking_date text,
  p_start_time text,
  p_end_time text
)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.bookings b
    where b.field_id::text = p_field_id
      and b.booking_date::date = p_booking_date::date
      and b.status is distinct from 'dibatalkan'
      and b.start_time::time < p_end_time::time
      and b.end_time::time > p_start_time::time
  );
$$;

grant execute on function public.get_booked_slots(text, text)
  to anon, authenticated;
grant execute on function public.get_booked_slots_range(text, text, text)
  to anon, authenticated;
grant execute on function public.has_booking_conflict(text, text, text, text)
  to anon, authenticated;
