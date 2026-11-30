alter table public.activities
    add column if not exists priority smallint not null default 2;

do $$
begin
    if not exists (
        select 1
        from pg_constraint
        where conrelid = 'public.activities'::regclass
          and conname = 'activities_priority_valid'
    ) then
        alter table public.activities
            add constraint activities_priority_valid
            check (priority between 1 and 3);
    end if;

    if not exists (
        select 1
        from pg_constraint
        where conrelid = 'public.activities'::regclass
          and conname = 'activities_name_length'
    ) then
        alter table public.activities
            add constraint activities_name_length
            check (char_length(btrim(name)) between 1 and 1000);
    end if;
end;
$$;

drop policy if exists "activities public insert" on public.activities;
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

grant insert on public.activities to anon, authenticated;

drop function if exists public.promote_backlog_item_to_activity(
    uuid,
    text,
    smallint,
    numeric
);
drop function if exists public.promote_backlog_item_to_activity(
    uuid,
    text,
    smallint,
    numeric,
    text,
    date
);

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
