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
--   spentHours   -> spent_hours (numeric, updated from execution records)
--   observation  -> observation (optional text)
--   dueDate      -> due_date (optional date)
create table public.activities (
    id uuid primary key default gen_random_uuid(),
    name text not null
        constraint activities_name_length
        check (char_length(trim(name)) between 1 and 1000),
    status text not null check (
        status in ('planned', 'in_progress', 'done')
    ),
    planned_hours numeric(8,2) not null check (planned_hours >= 0),
    spent_hours numeric(10,4) not null check (spent_hours >= 0),
    priority smallint not null default 2
        constraint activities_priority_valid
        check (priority between 1 and 3),
    observation text
        constraint activities_observation_length
        check (
            observation is null
            or char_length(btrim(observation)) between 1 and 2000
        ),
    due_date date
);

-- 3. ÍNDICES
create index idx_activities_status on public.activities(status);

-- 4. SEGURANÇA: ROW LEVEL SECURITY (RLS)
alter table public.activities enable row level security;

-- Política "leitura publica": libera apenas SELECT nesta migração inicial.
create policy "leitura publica"
    on public.activities
    for select
    to anon, authenticated
    using (true);

grant select on public.activities to anon, authenticated;

-- 5. STORAGE
insert into storage.buckets (id, name, public)
values ('activities', 'activities', true)
on conflict (id) do nothing;