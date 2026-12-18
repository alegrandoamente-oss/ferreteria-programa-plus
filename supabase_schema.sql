-- ============================================================================
-- Ferretería Programa Plus · Esquema SQL para Supabase
-- Ejecuta este script completo en: Supabase Dashboard > SQL Editor > New Query
-- ============================================================================

-- 1. Función para actualizar updated_at automáticamente en cada cambio
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- 2. Tabla: catalogo (productos)
create table if not exists public.catalogo (
  id text primary key,
  codigo text not null default '',
  categoria text not null default 'General',
  nombre text not null,
  medida text not null default '',
  publico bigint not null default 0 check (publico >= 0),
  mayorista bigint not null default 0 check (mayorista >= 0),
  cuanto_pagaron bigint not null default 0 check (cuanto_pagaron >= 0),
  deleted boolean not null default false,
  updated_at timestamptz not null default now()
);

create index if not exists catalogo_categoria_idx on public.catalogo (categoria);
create index if not exists catalogo_codigo_idx on public.catalogo (codigo);
create index if not exists catalogo_updated_at_idx on public.catalogo (updated_at desc);

drop trigger if exists trg_catalogo_updated_at on public.catalogo;
create trigger trg_catalogo_updated_at
  before update on public.catalogo
  for each row
  execute function public.set_updated_at();

-- 3. Tabla: ventas (historial editable)
create table if not exists public.ventas (
  id text primary key,
  fecha date not null default current_date,
  product_id text not null default '',
  descripcion text not null,
  cantidad numeric(12, 2) not null default 1 check (cantidad > 0),
  total bigint not null default 0 check (total >= 0),
  pagado bigint not null default 0 check (pagado >= 0),
  nota text not null default '',
  deleted boolean not null default false,
  updated_at timestamptz not null default now()
);

create index if not exists ventas_fecha_idx on public.ventas (fecha desc);
create index if not exists ventas_updated_at_idx on public.ventas (updated_at desc);

drop trigger if exists trg_ventas_updated_at on public.ventas;
create trigger trg_ventas_updated_at
  before update on public.ventas
  for each row
  execute function public.set_updated_at();

-- 4. Tabla: ajustes (configuración y categorías de la tienda)
create table if not exists public.ajustes (
  id text primary key default 'main',
  store_name text not null default 'Ferretería Programa Plus',
  location text not null default 'Asunción, Paraguay',
  whatsapp text not null default '',
  pin_enabled boolean not null default true,
  pin text not null default '1234',
  categories jsonb not null default '["Electricidad","Iluminación","Herramientas","Plomería","Fijaciones"]'::jsonb,
  updated_at timestamptz not null default now()
);

drop trigger if exists trg_ajustes_updated_at on public.ajustes;
create trigger trg_ajustes_updated_at
  before update on public.ajustes
  for each row
  execute function public.set_updated_at();

-- 5. Row Level Security (RLS)
-- Habilitamos RLS en todas las tablas.
-- Como esta app funciona sin login desde el navegador usando únicamente la
-- publishable key pública (nunca service_role), estas políticas permiten al
-- rol anon leer y escribir. Si en el futuro publicas la app abiertamente,
-- agrega Supabase Auth y cambia "to anon" por "to authenticated".
alter table public.catalogo enable row level security;
alter table public.ventas enable row level security;
alter table public.ajustes enable row level security;

drop policy if exists "catalogo_anon_all" on public.catalogo;
create policy "catalogo_anon_all"
  on public.catalogo
  for all
  to anon, authenticated
  using (true)
  with check (true);

drop policy if exists "ventas_anon_all" on public.ventas;
create policy "ventas_anon_all"
  on public.ventas
  for all
  to anon, authenticated
  using (true)
  with check (true);

drop policy if exists "ajustes_anon_all" on public.ajustes;
create policy "ajustes_anon_all"
  on public.ajustes
  for all
  to anon, authenticated
  using (true)
  with check (true);

-- 6. Nota:
-- Al abrir Ferretería Programa Plus con internet, la app sincroniza
-- automáticamente sus datos locales (cache offline) con estas tablas.
