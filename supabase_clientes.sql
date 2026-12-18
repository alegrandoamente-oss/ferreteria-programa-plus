-- ============================================================================
-- Ferretería Programa Plus · Tabla OPCIONAL: public.clientes
-- Script independiente: NO modifica catalogo, ventas ni ajustes existentes.
-- Ejecuta en: Supabase Dashboard > SQL Editor > New Query
-- ============================================================================

-- Asegurar función para updated_at (idempotente)
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Tabla: clientes
create table if not exists public.clientes (
  id text primary key,
  nombre text not null,
  telefono text not null default '',
  ci_ruc text not null default '',
  deleted boolean not null default false,
  updated_at timestamptz not null default now()
);

create index if not exists clientes_nombre_idx on public.clientes (nombre);
create index if not exists clientes_updated_at_idx on public.clientes (updated_at desc);

drop trigger if exists trg_clientes_updated_at on public.clientes;
create trigger trg_clientes_updated_at
  before update on public.clientes
  for each row
  execute function public.set_updated_at();

-- Row Level Security (RLS)
alter table public.clientes enable row level security;

drop policy if exists "clientes_anon_all" on public.clientes;
create policy "clientes_anon_all"
  on public.clientes
  for all
  to anon, authenticated
  using (true)
  with check (true);
