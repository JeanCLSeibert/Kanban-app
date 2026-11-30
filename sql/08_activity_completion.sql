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

create or replace function public.complete_activity(p_activity_id uuid)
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

revoke all on function public.complete_activity(uuid) from public;
grant execute on function public.complete_activity(uuid) to anon, authenticated;
