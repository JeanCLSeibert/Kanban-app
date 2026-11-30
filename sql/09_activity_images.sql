begin;

-- Upload público e limitado para demonstração; produção requer autenticação.
create table if not exists public.activity_images (
    id uuid primary key default gen_random_uuid(),
    activity_id uuid not null references public.activities(id) on delete cascade,
    storage_path text not null unique,
    created_at timestamptz not null default now(),
    constraint activity_images_path_matches_activity
        check (storage_path like activity_id::text || '/%')
);

create index if not exists idx_activity_images_activity_created
    on public.activity_images(activity_id, created_at);

alter table public.activity_images enable row level security;

drop policy if exists "activity images public read" on public.activity_images;
create policy "activity images public read"
    on public.activity_images
    for select
    to anon, authenticated
    using (true);

drop policy if exists "activity images public insert" on public.activity_images;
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
