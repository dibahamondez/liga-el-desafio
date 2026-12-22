-- =====================================================================
-- El Desafío · premios (stock de promos y quién ganó qué)
-- Ejecutar UNA vez en el SQL Editor. No borra datos.
-- Solo los organizadores (admins) pueden leer y escribir esta tabla.
-- Filas "i:..." = premio en stock {tipo, nombre, cant}
-- Filas "g:..." = premio entregado {fecha, liga, jugador, clave, item, tipo, nombre}
-- =====================================================================
create table if not exists public.premios (
  id          text primary key,
  data        jsonb not null,
  actualizado timestamptz not null default now()
);
alter table public.premios enable row level security;
drop policy if exists "admin premios" on public.premios;
create policy "admin premios" on public.premios
  for all using (public.es_admin()) with check (public.es_admin());
grant select, insert, update, delete on public.premios to authenticated, service_role;
do $$ begin
  begin alter publication supabase_realtime add table public.premios; exception when duplicate_object then null; end;
end $$;
