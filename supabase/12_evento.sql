-- =====================================================================
-- 12 · Evento especial (tercera "liga" que crea el organizador: Modo C, torneos, etc.)
-- Ejecutar una vez en Supabase → SQL Editor → Run. No borra datos.
-- Permite que inscripciones, vínculos, reportes y sanciones se guarden también para el evento
-- (columna liga = 'evento', y 'evento_test' para la liga de testeo).
-- La configuración del evento y su jornada van en la tabla liga (documentos "evento" y "estado_evento"),
-- que ya solo pueden escribir los organizadores.
-- =====================================================================
do $$
declare r record;
begin
  for r in select conrelid::regclass as tabla, conname from pg_constraint
           where contype = 'c'
             and conrelid in ('public.vinculos'::regclass, 'public.votos'::regclass, 'public.inscripciones'::regclass, 'public.sanciones'::regclass)
             and pg_get_constraintdef(oid) ilike '%liga%'
  loop
    execute format('alter table %s drop constraint %I', r.tabla, r.conname);
  end loop;
end $$;
alter table public.vinculos      add constraint vinculos_liga_check      check (liga in ('precon', 'b3', 'evento', 'precon_test', 'b3_test', 'evento_test'));
alter table public.votos         add constraint votos_liga_check         check (liga in ('precon', 'b3', 'evento', 'precon_test', 'b3_test', 'evento_test'));
alter table public.inscripciones add constraint inscripciones_liga_check check (liga in ('precon', 'b3', 'evento', 'precon_test', 'b3_test', 'evento_test'));
alter table public.sanciones     add constraint sanciones_liga_check     check (liga in ('precon', 'b3', 'evento', 'precon_test', 'b3_test', 'evento_test'));

-- Comprobar: deben salir 4 filas y todas incluir 'evento'
select conrelid::regclass as tabla, pg_get_constraintdef(oid) as regla
from pg_constraint
where contype = 'c' and conname in ('vinculos_liga_check', 'votos_liga_check', 'inscripciones_liga_check', 'sanciones_liga_check');
