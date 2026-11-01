-- Tabel Turnamen & Kegiatan UBSI
-- Jalankan seluruh script ini di Supabase -> SQL Editor -> New query -> Run.

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null default 'turnamen'
    check (category in ('turnamen', 'kegiatan')),
  sport_types text[] not null default '{}',
  event_date date not null,
  start_time time,
  end_time time,
  location text not null default 'UBSI Tegal',
  description text,
  poster_url text,
  registration_url text,
  is_published boolean not null default true,
  created_by uuid default auth.uid() references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);

-- Migrasi dari versi lama yang hanya punya satu kolom sport_type.
alter table public.events add column if not exists sport_types text[] not null default '{}';

do $do$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'events'
      and column_name = 'sport_type'
  ) then
    execute $sql$
      update public.events
      set sport_types = array[sport_type]
      where sport_type is not null
        and sport_type <> ''
        and cardinality(sport_types) = 0
    $sql$;
    execute 'alter table public.events drop constraint if exists events_sport_type_check';
    execute 'alter table public.events drop column if exists sport_type';
  end if;
end
$do$;

alter table public.events drop constraint if exists events_sport_types_check;
alter table public.events
  add constraint events_sport_types_check
  check (sport_types <@ array['futsal', 'badminton', 'basket', 'voli', 'padel']::text[]);

create index if not exists events_event_date_idx on public.events (event_date);

alter table public.events enable row level security;

grant select on public.events to anon, authenticated;
grant insert, update, delete on public.events to authenticated;

-- Semua orang boleh melihat event yang sudah dipublikasikan.
drop policy if exists "events_select_published" on public.events;
create policy "events_select_published"
  on public.events
  for select
  using (
    is_published = true
    or exists (
      select 1 from public.profiles
      where profiles.id = auth.uid() and profiles.role = 'admin'
    )
  );

-- Hanya admin yang boleh menambah event.
drop policy if exists "events_insert_admin" on public.events;
create policy "events_insert_admin"
  on public.events
  for insert
  with check (
    exists (
      select 1 from public.profiles
      where profiles.id = auth.uid() and profiles.role = 'admin'
    )
  );

-- Hanya admin yang boleh mengubah event.
drop policy if exists "events_update_admin" on public.events;
create policy "events_update_admin"
  on public.events
  for update
  using (
    exists (
      select 1 from public.profiles
      where profiles.id = auth.uid() and profiles.role = 'admin'
    )
  )
  with check (
    exists (
      select 1 from public.profiles
      where profiles.id = auth.uid() and profiles.role = 'admin'
    )
  );

-- Hanya admin yang boleh menghapus event.
drop policy if exists "events_delete_admin" on public.events;
create policy "events_delete_admin"
  on public.events
  for delete
  using (
    exists (
      select 1 from public.profiles
      where profiles.id = auth.uid() and profiles.role = 'admin'
    )
  );
