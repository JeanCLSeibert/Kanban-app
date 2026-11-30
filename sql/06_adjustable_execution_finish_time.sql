-- Permite corrigir o horário de término de uma execução ativa.
drop function if exists public.finish_activity_execution(uuid);
drop function if exists public.finish_activity_execution(uuid, timestamptz);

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

revoke all on function public.finish_activity_execution(uuid, timestamptz) from public;
grant execute on function public.finish_activity_execution(uuid, timestamptz)
    to anon, authenticated;
