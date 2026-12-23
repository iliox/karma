-- Run once in the Supabase SQL editor to create the shared Karma leaderboard.
create table public.scores (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) between 1 and 16),
  karma int not null check (karma between 0 and 200),
  seconds numeric not null check (seconds between 60 and 36000),
  created_at timestamptz not null default now()
);

-- Anyone may read and add scores; nobody may change or delete them from the game.
alter table public.scores enable row level security;
create policy "read scores" on public.scores for select to anon using (true);
create policy "add scores" on public.scores for insert to anon with check (true);
grant select, insert on public.scores to anon;
