-- =====================================================================
-- 14 · Quitar el voto "Espíritu de Commander" (opcional)
-- La página ya no usa la tabla chill. Ejecutar solo si quieres borrarla de Supabase:
-- SQL Editor → Run. Borra los votos que se hayan guardado; no toca nada más.
-- =====================================================================
drop table if exists public.chill;
