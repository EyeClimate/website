alter table public.articles
  add column if not exists is_featured boolean not null default false;

create index if not exists articles_featured_published_at_idx
  on public.articles(is_featured, published_at desc)
  where status = 'published';

