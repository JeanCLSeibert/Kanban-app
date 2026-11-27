-- ============================================================================
-- ARQUIVO: 01_schema.sql
-- DESCRIÇÃO: Esquema mapeado estritamente para Activity e ActivityStatus
-- ============================================================================

-- 1. EXTENSÃO PARA UUID
create extension if not exists "pgcrypto";

-- 2. TABELA PRINCIPAL: activities
-- Mapeamento direto dos campos de Activity:
--   activtyId    -> id (uuid primary key)
--   name         -> name (text)
--   status       -> status (text restrito aos valores de ActivityStatus)
--   plannedHours -> planned_hours (numeric)
--   spentHours   -> spent_hours (numeric)
create table public.activities (
    id uuid primary key default gen_random_uuid(),
    name text not null check (char_length(trim(name)) > 0),
    status text not null check (
        status in ('planned', 'in_progress', 'done')
    ),
    planned_hours numeric(8,2) not null check (planned_hours >= 0),
    spent_hours numeric(8,2) not null check (spent_hours >= 0)
);

-- 3. ÍNDICES
create index idx_activities_status on public.activities(status);

-- 4. SEGURANÇA: ROW LEVEL SECURITY (RLS)
alter table public.activities enable row level security;

-- Política "leitura publica": libera apenas SELECT para anon e authenticated.
-- INSERT, UPDATE e DELETE permanecem bloqueados via API pública.
create policy "leitura publica"
    on public.activities
    for select
    to anon, authenticated
    using (true);

-- 5. STORAGE
insert into storage.buckets (id, name, public)
values ('activities', 'activities', true)
on conflict (id) do nothing;