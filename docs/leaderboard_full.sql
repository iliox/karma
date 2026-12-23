-- Run once in the Supabase SQL editor: the leaderboard for the five-chapter game.
-- The older "scores" table (level 1 only) is left as it is.
create table public.scores_full (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) between 1 and 16),
  karma int not null check (karma between 0 and 2000),
  seconds numeric not null check (seconds between 180 and 86400),
  created_at timestamptz not null default now()
);

-- Anyone may read and add scores; nobody may change or delete them from the game.
alter table public.scores_full enable row level security;
create policy "read scores" on public.scores_full for select to anon using (true);
create policy "add scores" on public.scores_full for insert to anon with check (true);
grant select, insert on public.scores_full to anon;
