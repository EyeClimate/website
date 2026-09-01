create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references auth.users(id) on delete cascade,
  title text not null default '',
  slug text not null unique,
  excerpt text not null default '',
  category text not null default 'News',
  cover_image_url text,
  body_markdown text not null default '',
  status text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists articles_author_id_idx on public.articles(author_id);
create index if not exists articles_status_published_at_idx on public.articles(status, published_at desc);

grant select on public.articles to anon;
grant select, insert, update, delete on public.articles to authenticated;
grant all on public.articles to service_role;

alter table public.articles enable row level security;

create policy "Published articles are publicly readable"
on public.articles for select
using (status = 'published' or (select auth.uid()) = author_id);

create policy "Authors can create their own articles"
on public.articles for insert to authenticated
with check ((select auth.uid()) = author_id);

create policy "Authors can update their own articles"
on public.articles for update to authenticated
using ((select auth.uid()) = author_id)
with check ((select auth.uid()) = author_id);

create policy "Authors can delete their own articles"
on public.articles for delete to authenticated
using ((select auth.uid()) = author_id);

drop trigger if exists articles_set_updated_at on public.articles;
create trigger articles_set_updated_at
  before update on public.articles
  for each row execute procedure public.set_updated_at();

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'article-images',
  'article-images',
  true,
  10485760,
  array['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create policy "Article images are publicly readable"
on storage.objects for select
using (bucket_id = 'article-images');

create policy "Authors can upload article images"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'article-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

create policy "Authors can update article images"
on storage.objects for update to authenticated
using (
  bucket_id = 'article-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
)
with check (
  bucket_id = 'article-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

create policy "Authors can delete article images"
on storage.objects for delete to authenticated
using (
  bucket_id = 'article-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);
