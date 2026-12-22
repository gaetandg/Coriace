-- A daily write (see .github/workflows/keep-alive.yml), so Supabase sees activity on the free
-- project and does not pause it. Run once in the Supabase SQL editor (or with `supabase db push`).

create table if not exists public.keep_alive (
  id integer primary key default 1 check (id = 1),
  pinged_at timestamptz not null default now()
);
insert into public.keep_alive (id) values (1) on conflict (id) do nothing;
alter table public.keep_alive enable row level security;

-- No policy: nobody reads or writes the table through the API, only through ping(), which can do
-- nothing but move one timestamp.
create or replace function public.ping()
returns timestamptz
language sql
security definer
set search_path = ''
as $$
  update public.keep_alive set pinged_at = now() where id = 1 returning pinged_at;
$$;
revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;
