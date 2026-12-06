-- DESTRUTIVO: apaga os dados e objetos das tabelas do Kanban e recria o banco.
-- Execute no SQL Editor do Supabase somente no projeto correto.
-- O bucket "activities" e seus arquivos são preservados; arquivos do Storage
-- devem ser removidos pelo Storage API, não diretamente pelas tabelas internas.

begin;

drop table if exists public.activity_executions cascade;
drop table if exists public.backlog_items cascade;
drop table if exists public.activity_images cascade;
drop table if exists public.activities cascade;

drop function if exists public.start_activity_execution(uuid);
drop function if exists public.finish_activity_execution(uuid);
drop function if exists public.finish_activity_execution(uuid, timestamptz);
drop function if exists public.add_activity_execution_time();
drop function if exists public.complete_activity(uuid);
drop function if exists public.update_activity_status(uuid, text);
drop function if exists public.promote_backlog_item_to_activity(uuid, text, smallint, numeric);
drop function if exists public.promote_backlog_item_to_activity(
    uuid,
    text,
    smallint,
    numeric,
    text,
    date
);

create extension if not exists "pgcrypto";

create table public.activities (
    id uuid primary key default gen_random_uuid(),
    name text not null check (char_length(trim(name)) between 1 and 1000),
    status text not null check (
        status in ('planned', 'in_progress', 'done')
    ),
    planned_hours numeric(8,2) not null check (planned_hours >= 0),
    spent_hours numeric(10,4) not null check (spent_hours >= 0),
    priority smallint not null default 2 check (priority between 1 and 3),
    observation text
        constraint activities_observation_length
        check (
            observation is null
            or char_length(btrim(observation)) between 1 and 2000
        ),
    due_date date
);

create table public.activity_images (
    id uuid primary key default gen_random_uuid(),
    activity_id uuid not null references public.activities(id) on delete cascade,
    storage_path text not null unique,
    created_at timestamptz not null default now(),
    constraint activity_images_path_matches_activity
        check (storage_path like activity_id::text || '/%')
);

create index idx_activity_images_activity_created
    on public.activity_images(activity_id, created_at);

alter table public.activity_images enable row level security;

create policy "activity images public read"
    on public.activity_images
    for select
    to anon, authenticated
    using (true);

create policy "activity images public insert"
    on public.activity_images
    for insert
    to anon, authenticated
    with check (
        exists (
            select 1
            from public.activities as activity
            where activity.id = activity_images.activity_id
        )
        and exists (
            select 1
            from storage.objects as image_object
            where image_object.bucket_id = 'activities'
              and image_object.name = activity_images.storage_path
        )
    );

grant select, insert on public.activity_images to anon, authenticated;

create index idx_activities_status on public.activities(status);

alter table public.activities enable row level security;

create policy "leitura publica"
    on public.activities
    for select
    to anon, authenticated
    using (true);

create policy "activities public insert"
    on public.activities
    for insert
    to anon, authenticated
    with check (
        char_length(btrim(name)) between 1 and 1000
        and status = 'planned'
        and planned_hours >= 0
        and spent_hours = 0
        and priority between 1 and 3
    );

grant select, insert on public.activities to anon, authenticated;

create table public.activity_executions (
    id uuid primary key default gen_random_uuid(),
    activity_id uuid not null references public.activities(id) on delete cascade,
    started_at timestamptz not null default clock_timestamp(),
    finished_at timestamptz,
    constraint activity_execution_finish_after_start
        check (finished_at is null or finished_at >= started_at)
);

create unique index idx_activity_executions_one_active_per_activity
    on public.activity_executions(activity_id)
    where finished_at is null;

create index idx_activity_executions_activity_started
    on public.activity_executions(activity_id, started_at desc);

alter table public.activity_executions enable row level security;

create policy "leitura publica"
    on public.activity_executions
    for select
    to anon, authenticated
    using (true);

grant select on public.activity_executions to anon, authenticated;

create or replace function public.add_activity_execution_time()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
    if old.finished_at is null and new.finished_at is not null then
        update public.activities
        set spent_hours = spent_hours
            + (extract(epoch from (new.finished_at - new.started_at)) / 3600)
        where id = new.activity_id;
    end if;

    return new;
end;
$$;

create trigger activity_execution_add_time
after update of finished_at on public.activity_executions
for each row
execute function public.add_activity_execution_time();

revoke all on function public.add_activity_execution_time() from public;

create or replace function public.start_activity_execution(p_activity_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    activity public.activities;
    execution public.activity_executions;
begin
    select *
    into activity
    from public.activities
    where id = p_activity_id
    for update;

    if not found then
        raise exception 'A atividade não foi encontrada.';
    end if;
    if activity.status = 'done' then
        raise exception 'Não é possível iniciar uma atividade concluída.';
    end if;

    insert into public.activity_executions (activity_id)
    values (p_activity_id)
    returning * into execution;

    return jsonb_build_object(
        'id', execution.id,
        'activity_id', execution.activity_id,
        'started_at', execution.started_at,
        'finished_at', execution.finished_at
    );
end;
$$;

create function public.complete_activity(p_activity_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    activity public.activities;
begin
    select *
    into activity
    from public.activities
    where id = p_activity_id
    for update;

    if not found then
        raise exception 'A atividade não foi encontrada.';
    end if;
    if activity.status = 'done' then
        return jsonb_build_object(
            'id', activity.id,
            'name', activity.name,
            'status', activity.status,
            'planned_hours', activity.planned_hours,
            'spent_hours', activity.spent_hours,
            'priority', activity.priority,
            'observation', activity.observation,
            'due_date', activity.due_date
        );
    end if;
    if exists (
        select 1
        from public.activity_executions
        where activity_id = p_activity_id
          and finished_at is null
    ) then
        raise exception 'Encerre a execução antes de concluir a atividade.';
    end if;

    update public.activities
    set status = 'done'
    where id = p_activity_id
    returning * into activity;

    return jsonb_build_object(
        'id', activity.id,
        'name', activity.name,
        'status', activity.status,
        'planned_hours', activity.planned_hours,
        'spent_hours', activity.spent_hours,
        'priority', activity.priority,
        'observation', activity.observation,
        'due_date', activity.due_date
    );
end;
$$;

create function public.update_activity_status(
    p_activity_id uuid,
    p_status text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    activity public.activities;
begin
    if p_status is null or p_status not in ('planned', 'in_progress') then
        raise exception 'Status inválido para movimentação.';
    end if;

    select *
    into activity
    from public.activities
    where id = p_activity_id
    for update;

    if not found then
        raise exception 'A atividade não foi encontrada.';
    end if;
    if activity.status = 'done' then
        raise exception 'Uma atividade concluída não pode ser movida.';
    end if;

    update public.activities
    set status = p_status
    where id = p_activity_id
    returning * into activity;

    return jsonb_build_object(
        'id', activity.id,
        'name', activity.name,
        'status', activity.status,
        'planned_hours', activity.planned_hours,
        'spent_hours', activity.spent_hours,
        'priority', activity.priority,
        'observation', activity.observation,
        'due_date', activity.due_date
    );
end;
$$;

create function public.finish_activity_execution(
    p_activity_id uuid,
    p_finished_at timestamptz default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    execution public.activity_executions;
    finish_time timestamptz;
begin
    select *
    into execution
    from public.activity_executions
    where activity_id = p_activity_id
      and finished_at is null
    for update;

    if not found then
        raise exception 'Não há execução em andamento para esta atividade.';
    end if;

    finish_time := coalesce(p_finished_at, clock_timestamp());
    if finish_time > clock_timestamp() then
        raise exception 'O horário de término não pode estar no futuro.';
    end if;
    if finish_time < execution.started_at then
        raise exception 'O horário de término não pode ser anterior ao início.';
    end if;

    update public.activity_executions
    set finished_at = finish_time
    where id = execution.id
    returning * into execution;

    return jsonb_build_object(
        'id', execution.id,
        'activity_id', execution.activity_id,
        'started_at', execution.started_at,
        'finished_at', execution.finished_at
    );
end;
$$;

revoke all on function public.start_activity_execution(uuid) from public;
revoke all on function public.complete_activity(uuid) from public;
revoke all on function public.update_activity_status(uuid, text) from public;
revoke all on function public.finish_activity_execution(uuid, timestamptz) from public;
grant execute on function public.start_activity_execution(uuid) to anon, authenticated;
grant execute on function public.complete_activity(uuid) to anon, authenticated;
grant execute on function public.update_activity_status(uuid, text) to anon, authenticated;
grant execute on function public.finish_activity_execution(uuid, timestamptz) to anon, authenticated;

create table public.backlog_items (
    id uuid primary key default gen_random_uuid(),
    description text not null
        constraint backlog_items_description_length
        check (char_length(btrim(description)) between 10 and 1000),
    priority smallint not null default 2
        constraint backlog_items_priority_valid
        check (priority between 1 and 3),
    status text not null default 'backlog'
        constraint backlog_items_status_valid
        check (status in ('backlog', 'in_progress', 'done')),
    created_at timestamptz not null default now()
);

create index backlog_items_created_at_desc_idx
    on public.backlog_items(created_at desc);

alter table public.backlog_items enable row level security;

create policy "backlog items public read"
    on public.backlog_items
    for select
    using (true);

create policy "backlog items public insert"
    on public.backlog_items
    for insert
    to anon, authenticated
    with check (
        char_length(btrim(description)) between 10 and 1000
        and priority between 1 and 3
        and status = 'backlog'
    );

grant select, insert on public.backlog_items to anon, authenticated;

create function public.promote_backlog_item_to_activity(
    p_backlog_item_id uuid,
    p_name text,
    p_priority smallint,
    p_planned_hours numeric,
    p_observation text default null,
    p_due_date date default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    backlog_item public.backlog_items;
    activity public.activities;
begin
    select *
    into backlog_item
    from public.backlog_items
    where id = p_backlog_item_id
    for update;

    if not found then
        raise exception 'O item do backlog não foi encontrado.';
    end if;

    insert into public.activities (
        name,
        status,
        planned_hours,
        spent_hours,
        priority,
        observation,
        due_date
    )
    values (
        btrim(p_name),
        'planned',
        p_planned_hours,
        0,
        p_priority,
        nullif(btrim(p_observation), ''),
        p_due_date
    )
    returning * into activity;

    delete from public.backlog_items
    where id = backlog_item.id;

    return jsonb_build_object(
        'id', activity.id,
        'name', activity.name,
        'status', activity.status,
        'planned_hours', activity.planned_hours,
        'spent_hours', activity.spent_hours,
        'priority', activity.priority,
        'observation', activity.observation,
        'due_date', activity.due_date
    );
end;
$$;

revoke all on function public.promote_backlog_item_to_activity(
    uuid,
    text,
    smallint,
    numeric,
    text,
    date
) from public;
grant execute on function public.promote_backlog_item_to_activity(
    uuid,
    text,
    smallint,
    numeric,
    text,
    date
) to anon, authenticated;

insert into public.activities (
    id,
    name,
    status,
    planned_hours,
    spent_hours,
    priority,
    observation,
    due_date
)
values
    ('a0000000-0000-4000-8000-000000000001', 'Configurar estrutura inicial do projeto Flutter', 'done', 8.00, 7.50, 1, 'Validar também a configuração de execução nos dispositivos móveis.', '2026-12-10'),
    ('a0000000-0000-4000-8000-000000000002', 'Criar modelo de domínio Activity e enum ActivityStatus', 'done', 4.00, 4.00, 2, null, null),
    ('a0000000-0000-4000-8000-000000000003', 'Implementar repositório de atividades com Supabase', 'in_progress', 12.00, 8.50, 1, 'Conferir as políticas RLS para operações de leitura e cadastro.', '2026-12-12'),
    ('a0000000-0000-4000-8000-000000000004', 'Desenvolver tela principal do quadro Kanban', 'in_progress', 16.00, 6.00, 2, null, null),
    ('a0000000-0000-4000-8000-000000000005', 'Validar cálculo de horas planejadas versus horas gastas', 'in_progress', 5.00, 4.50, 1, null, null),
    ('a0000000-0000-4000-8000-000000000006', 'Implementar movimentação de cartões entre colunas', 'planned', 10.00, 0.00, 3, null, null),
    ('a0000000-0000-4000-8000-000000000007', 'Escrever testes unitários para a entidade Activity', 'planned', 6.00, 0.00, 2, 'Incluir casos de horários inválidos e limites do formulário.', '2026-12-20'),
    ('a0000000-0000-4000-8000-000000000008', 'Refatorar componentes visuais dos cartões', 'planned', 8.00, 0.00, 3, null, null);

insert into public.backlog_items (id, description, priority)
values
    ('b0000000-0000-4000-8000-000000000001', 'Adicionar filtro de prioridade às atividades do quadro.', 2),
    ('b0000000-0000-4000-8000-000000000002', 'Permitir reorganizar visualmente os itens do backlog.', 1),
    ('b0000000-0000-4000-8000-000000000003', 'Exibir um resumo semanal do progresso das atividades.', 3);

insert into storage.buckets (
    id,
    name,
    public,
    file_size_limit,
    allowed_mime_types
)
values (
    'activities',
    'activities',
    true,
    5242880,
    array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set name = excluded.name,
    public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "activity storage public read" on storage.objects;
create policy "activity storage public read"
    on storage.objects
    for select
    to anon, authenticated
    using (bucket_id = 'activities');

drop policy if exists "activity storage public insert" on storage.objects;
create policy "activity storage public insert"
    on storage.objects
    for insert
    to anon, authenticated
    with check (
        storage.objects.bucket_id = 'activities'
        and storage.extension(storage.objects.name) in ('jpg', 'png', 'webp')
        and exists (
            select 1
            from public.activities as activity
            where activity.id::text =
                (storage.foldername(storage.objects.name))[1]
        )
    );

commit;

select
    (select count(*) from public.activities) as total_activities,
    (select count(*) from public.activity_executions) as total_executions,
    (select count(*) from public.backlog_items) as total_backlog_items;
