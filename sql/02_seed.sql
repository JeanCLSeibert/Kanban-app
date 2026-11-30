-- ============================================================================
-- ARQUIVO: 02_seed.sql
-- DESCRIÇÃO: Carga inicial de 8 registros usando apenas planned, in_progress e done
-- ============================================================================

begin;

insert into public.activities (
    id,
    name,
    status,
    planned_hours,
    spent_hours,
    priority
)
values
    (
        'a0000000-0000-4000-8000-000000000001',
        'Configurar estrutura inicial do projeto Flutter',
        'done',
        8.00,
        7.50,
        1
    ),
    (
        'a0000000-0000-4000-8000-000000000002',
        'Criar modelo de domínio Activity e enum ActivityStatus',
        'done',
        4.00,
        4.00,
        2
    ),
    (
        'a0000000-0000-4000-8000-000000000003',
        'Implementar repositório de atividades com Supabase',
        'in_progress',
        12.00,
        8.50,
        1
    ),
    (
        'a0000000-0000-4000-8000-000000000004',
        'Desenvolver tela principal do quadro Kanban',
        'in_progress',
        16.00,
        6.00,
        2
    ),
    (
        'a0000000-0000-4000-8000-000000000005',
        'Validar cálculo de horas planejadas versus horas gastas',
        'in_progress',
        5.00,
        4.50,
        1
    ),
    (
        'a0000000-0000-4000-8000-000000000006',
        'Implementar movimentação de cartões entre colunas',
        'planned',
        10.00,
        0.00,
        3
    ),
    (
        'a0000000-0000-4000-8000-000000000007',
        'Escrever testes unitários para a entidade Activity',
        'planned',
        6.00,
        0.00,
        2
    ),
    (
        'a0000000-0000-4000-8000-000000000008',
        'Refatorar componentes visuais dos cartões',
        'planned',
        8.00,
        0.00,
        3
    )
on conflict (id) do nothing;

commit;

-- CONSULTA DE CONFERÊNCIA
select count(*) as total_activities from public.activities;