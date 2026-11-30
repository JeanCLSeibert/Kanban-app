-- Backlog global: itens sem vínculo obrigatório com projeto ou usuário.
create table if not exists public.backlog_items (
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

create index if not exists backlog_items_created_at_desc_idx
    on public.backlog_items (created_at desc);

alter table public.backlog_items enable row level security;

drop policy if exists "backlog items public read" on public.backlog_items;
create policy "backlog items public read"
    on public.backlog_items
    for select
    using (true);

drop policy if exists "backlog items public insert" on public.backlog_items;
create policy "backlog items public insert"
    on public.backlog_items
    for insert
    to anon, authenticated
    with check (
        char_length(btrim(description)) between 10 and 1000
        and priority between 1 and 3
        and status = 'backlog'
    );

grant select, insert on table public.backlog_items to anon, authenticated;

insert into public.backlog_items (
    id,
    description,
    priority
)
values
    (
        'b0000000-0000-4000-8000-000000000001',
        'Adicionar filtro de prioridade às atividades do quadro.',
        2
    ),
    (
        'b0000000-0000-4000-8000-000000000002',
        'Permitir reorganizar visualmente os itens do backlog.',
        1
    ),
    (
        'b0000000-0000-4000-8000-000000000003',
        'Exibir um resumo semanal do progresso das atividades.',
        3
    )
on conflict (id) do nothing;
