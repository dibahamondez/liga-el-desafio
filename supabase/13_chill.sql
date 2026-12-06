-- =====================================================================
-- 13 · Espíritu de Commander: el alma de la mesa (voto al terminar cada mesa)
-- Ejecutar una vez en Supabase → SQL Editor → Run. No borra datos.
-- Cada jugador con cuenta vota, al terminar su mesa, por quien más le gustó jugar.
-- Una fila por jugador y liga: data = {fecha, v:{ronda: jugador votado}}.
-- El voto es secreto: lo ve solo quien votó y los organizadores.
-- =====================================================================
create table if not exists public.chill (
  user_id     uuid not null references auth.users(id) on delete cascade,
  liga        text not null default 'precon'
              check (liga in ('precon', 'b3', 'evento', 'precon_test', 'b3_test', 'evento_test')),
  data        jsonb not null default '{}'::jsonb,
  actualizado timestamptz not null default now(),
  primary key (user_id, liga)
);
alter table public.chill enable row level security;

drop policy if exists "ver chill" on public.chill;
drop policy if exists "votar chill" on public.chill;
drop policy if exists "cambiar chill" on public.chill;
drop policy if exists "borrar chill" on public.chill;
create policy "ver chill"     on public.chill for select using (user_id = auth.uid() or public.es_admin());
create policy "votar chill"   on public.chill for insert with check (user_id = auth.uid());
create policy "cambiar chill" on public.chill for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "borrar chill"  on public.chill for delete using (user_id = auth.uid() or public.es_admin());

grant select, insert, update, delete on public.chill to authenticated;

do $$ begin
  alter publication supabase_realtime add table public.chill;
exception when duplicate_object then null; end $$;

-- Comprobar: debe salir 1 fila con la tabla "chill" y rls = true
select relname as tabla, relrowsecurity as rls from pg_class where relname = 'chill';
