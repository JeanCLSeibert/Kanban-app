-- Registra cada período de execução e atualiza o total da atividade ao encerrar.
create extension if not exists "pgcrypto";

alter table public.activities
    alter column spent_hours type numeric(10,4)
    using spent_hours::numeric(10,4);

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

drop function if exists public.finish_activity_execution(uuid);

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
revoke all on function public.finish_activity_execution(uuid, timestamptz) from public;
grant execute on function public.start_activity_execution(uuid) to anon, authenticated;
grant execute on function public.finish_activity_execution(uuid, timestamptz) to anon, authenticated;
