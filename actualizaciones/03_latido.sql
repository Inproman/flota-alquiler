-- Evita que Supabase pause el proyecto gratuito por falta de uso.
-- Crea una pequeña tabla «latidos» donde el aviso automático de GitHub escribe una línea cada día.
-- Pegar entero en Supabase > SQL Editor > New query, y pulsar «Run». Se puede ejecutar más de una vez.

create table if not exists public.latidos (
  id bigint generated always as identity primary key,
  creado timestamptz not null default now()
);
alter table public.latidos enable row level security;  -- nadie puede leerla ni tocarla desde fuera

create or replace function public.latido() returns timestamptz
language plpgsql security definer set search_path = public as $$
begin
  insert into public.latidos default values;
  delete from public.latidos where creado < now() - interval '30 days';
  return now();
end $$;

revoke all on function public.latido() from public;
grant execute on function public.latido() to anon, authenticated;

select public.latido() as primer_latido;
