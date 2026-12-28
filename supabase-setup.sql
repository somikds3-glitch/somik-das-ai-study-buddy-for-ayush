-- Ayush AI Study Buddy: backend recording (Supabase free tier)
-- Run once in Supabase SQL Editor. Insert-only for the public anon key;
-- NO select policy, so nobody can read events from the website.
-- Somik reads privately in the Supabase dashboard (Table Editor / SQL Editor).

create table if not exists public.ayush_study_events (
  id          bigint generated always as identity primary key,
  created_at  timestamptz not null default now(),          -- server timestamp
  client_ts   timestamptz,                                  -- Ayush device timestamp
  event_type  text not null check (char_length(event_type) between 1 and 64),
  device_id   text check (char_length(device_id) <= 64),
  session_id  text check (char_length(session_id) <= 64),
  payload     jsonb not null default '{}'::jsonb,
  state       jsonb not null default '{}'::jsonb,           -- full progress snapshot after event
  constraint ayush_payload_size check (pg_column_size(payload) < 20000),
  constraint ayush_state_size   check (pg_column_size(state)   < 20000)
);

create index if not exists ayush_study_events_created_idx
  on public.ayush_study_events (created_at desc);
create index if not exists ayush_study_events_type_idx
  on public.ayush_study_events (event_type, created_at desc);

alter table public.ayush_study_events enable row level security;

drop policy if exists "anon insert study events" on public.ayush_study_events;
create policy "anon insert study events"
  on public.ayush_study_events
  for insert
  to anon
  with check (true);
-- Deliberately no SELECT/UPDATE/DELETE policy for anon or authenticated.
-- Dashboard access uses Somik's own Supabase login (service role bypasses RLS).
