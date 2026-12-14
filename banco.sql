-- Sterling: cole tudo no SQL Editor do Supabase e clique em Run.
create table if not exists public.registros (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  tipo text not null check (tipo in ('profile','plans','exercises','sessions')),
  id text not null check (char_length(id) between 1 and 80),
  dados jsonb not null check (octet_length(dados::text) < 200000),
  primary key (user_id, tipo, id)
);

alter table public.registros enable row level security;

-- Cada pessoa le e altera somente as proprias linhas.
drop policy if exists "cada pessoa ve so os seus dados" on public.registros;
create policy "cada pessoa ve so os seus dados" on public.registros
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

revoke all on public.registros from anon, authenticated;
grant select, insert, update, delete on public.registros to authenticated;
