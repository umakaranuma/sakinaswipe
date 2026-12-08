-- Sakina Swipe: the database behind accounts. Paste the whole file into the
-- Supabase SQL Editor and run it. Running it again is safe.
--
-- Every table is protected by row level security: a signed-in user can reach
-- only their own rows, and nobody signed out can reach anything. Deleting a
-- user removes all of their rows.

-- One row per account, filled in automatically.
create table if not exists public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  email text,
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (user_id, email) values (new.id, new.email)
  on conflict (user_id) do update set email = excluded.email;
  return new;
end;
$$;

drop trigger if exists on_auth_user_changed on auth.users;
create trigger on_auth_user_changed
  after insert or update of email on auth.users
  for each row execute function public.handle_new_user();

-- Accounts created before this script ran.
insert into public.profiles (user_id, email)
select id, email from auth.users
on conflict (user_id) do nothing;

-- Reading preferences.
create table if not exists public.user_settings (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  intent text,
  reading_theme text not null,
  text_size int not null,
  show_arabic boolean not null,
  show_transliteration boolean not null,
  show_translation boolean not null,
  updated_at timestamptz not null default now()
);

-- Where the user stopped reading the Quran.
create table if not exists public.reading_positions (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  surah int not null,
  verse int not null,
  updated_at timestamptz not null default now()
);

-- Saved cards, most recently saved first.
create table if not exists public.bookmarks (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  card_ids text[] not null default '{}',
  updated_at timestamptz not null default now()
);

-- Daily practice reminders (morning, evening, before sleep).
create table if not exists public.reminders (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  slot text not null,
  minute_of_day int not null check (minute_of_day between 0 and 1439),
  is_enabled boolean not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, slot)
);

-- The user's prayer times, preset and their own.
create table if not exists public.prayer_times (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  prayer_id int not null,
  name text not null,
  type text not null,
  minute_of_day int not null check (minute_of_day between 0 and 1439),
  is_tracked boolean not null,
  is_reminder_on boolean not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, prayer_id)
);

-- Which prayers were ticked and what was counted on a day.
create table if not exists public.daily_ticks (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  prayed_ids int[] not null default '{}',
  counts jsonb not null default '{}',
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);

-- The history behind streaks, one row per active day.
create table if not exists public.daily_records (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  prayers_prayed int not null,
  prayers_tracked int not null,
  recitations int not null,
  routines text[] not null default '{}',
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);

-- Written only by the RevenueCat webhook (supabase/functions); users may read
-- their own. The app itself asks RevenueCat, not this table.
create table if not exists public.subscriptions (
  user_id uuid primary key references auth.users (id) on delete cascade,
  is_active boolean not null,
  will_renew boolean not null,
  product_id text,
  store text,
  environment text,
  expires_at timestamptz,
  last_event text not null,
  last_event_at timestamptz not null,
  updated_at timestamptz not null default now()
);

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists touch_user_settings on public.user_settings;
create trigger touch_user_settings before update on public.user_settings
  for each row execute function public.touch_updated_at();

drop trigger if exists touch_reading_positions on public.reading_positions;
create trigger touch_reading_positions before update on public.reading_positions
  for each row execute function public.touch_updated_at();

drop trigger if exists touch_bookmarks on public.bookmarks;
create trigger touch_bookmarks before update on public.bookmarks
  for each row execute function public.touch_updated_at();

drop trigger if exists touch_reminders on public.reminders;
create trigger touch_reminders before update on public.reminders
  for each row execute function public.touch_updated_at();

drop trigger if exists touch_prayer_times on public.prayer_times;
create trigger touch_prayer_times before update on public.prayer_times
  for each row execute function public.touch_updated_at();

drop trigger if exists touch_daily_ticks on public.daily_ticks;
create trigger touch_daily_ticks before update on public.daily_ticks
  for each row execute function public.touch_updated_at();

drop trigger if exists touch_daily_records on public.daily_records;
create trigger touch_daily_records before update on public.daily_records
  for each row execute function public.touch_updated_at();

drop trigger if exists touch_subscriptions on public.subscriptions;
create trigger touch_subscriptions before update on public.subscriptions
  for each row execute function public.touch_updated_at();

-- Row level security.

alter table public.user_settings enable row level security;
drop policy if exists "own rows" on public.user_settings;
create policy "own rows" on public.user_settings for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.user_settings from anon;
grant select, insert, update, delete on public.user_settings to authenticated;

alter table public.reading_positions enable row level security;
drop policy if exists "own rows" on public.reading_positions;
create policy "own rows" on public.reading_positions for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.reading_positions from anon;
grant select, insert, update, delete on public.reading_positions to authenticated;

alter table public.bookmarks enable row level security;
drop policy if exists "own rows" on public.bookmarks;
create policy "own rows" on public.bookmarks for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.bookmarks from anon;
grant select, insert, update, delete on public.bookmarks to authenticated;

alter table public.reminders enable row level security;
drop policy if exists "own rows" on public.reminders;
create policy "own rows" on public.reminders for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.reminders from anon;
grant select, insert, update, delete on public.reminders to authenticated;

alter table public.prayer_times enable row level security;
drop policy if exists "own rows" on public.prayer_times;
create policy "own rows" on public.prayer_times for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.prayer_times from anon;
grant select, insert, update, delete on public.prayer_times to authenticated;

alter table public.daily_ticks enable row level security;
drop policy if exists "own rows" on public.daily_ticks;
create policy "own rows" on public.daily_ticks for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.daily_ticks from anon;
grant select, insert, update, delete on public.daily_ticks to authenticated;

alter table public.daily_records enable row level security;
drop policy if exists "own rows" on public.daily_records;
create policy "own rows" on public.daily_records for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.daily_records from anon;
grant select, insert, update, delete on public.daily_records to authenticated;

alter table public.profiles enable row level security;
drop policy if exists "read own" on public.profiles;
create policy "read own" on public.profiles for select to authenticated
  using ((select auth.uid()) = user_id);
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant all on public.profiles to service_role;

alter table public.subscriptions enable row level security;
drop policy if exists "read own" on public.subscriptions;
create policy "read own" on public.subscriptions for select to authenticated
  using ((select auth.uid()) = user_id);
revoke all on public.subscriptions from anon, authenticated;
grant select on public.subscriptions to authenticated;
grant all on public.subscriptions to service_role;

-- "Delete account" in the app. Removes the caller, and with them every row above.
create or replace function public.delete_my_account()
returns void
language sql
security definer
set search_path = public
as $$
  delete from auth.users where id = auth.uid();
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
