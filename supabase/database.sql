create extension if not exists "uuid-ossp";


-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.tickets (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  description text NOT NULL,
  category text,
  sentiment text,
  processed boolean NOT NULL DEFAULT false,
  created_by uuid,
  is_public boolean NOT NULL DEFAULT false,
  public_contact text,
  CONSTRAINT tickets_pkey PRIMARY KEY (id),
  CONSTRAINT tickets_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id)
);

alter table public.tickets enable row level security;

create index if not exists idx_tickets_created_by on public.tickets(created_by);

create index if not exists idx_tickets_is_public on public.tickets(is_public);

-- 1) SELECT: usuarios autenticados ven SOLO sus tickets
create policy "tickets_select_own"
on public.tickets
for select
to authenticated
using (created_by = auth.uid());

-- 2) INSERT: autenticado solo puede insertar tickets con su created_by
create policy "tickets_insert_authenticated_own"
on public.tickets
for insert
to authenticated
with check (
  created_by = auth.uid()
  and is_public = false
);

-- 3) INSERT público: anon puede insertar SOLO tickets públicos sin created_by
create policy "tickets_insert_public_anon"
on public.tickets
for insert
to anon
with check (
  created_by is null
  and is_public = true
);
-- 3) SELECT público: anon puede visualizar SOLO tickets públicos sin created_by
create policy "tickets_select_public_anon"
on public.tickets
for select
to anon
using (
  is_public = true
);