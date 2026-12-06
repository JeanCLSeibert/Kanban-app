create or replace function public.update_activity_status(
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

revoke all on function public.update_activity_status(uuid, text) from public;
grant execute on function public.update_activity_status(uuid, text) to anon, authenticated;
