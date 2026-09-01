create table if not exists public.publications (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  publication_date date not null,
  venue text not null default '',
  highlights text not null default '',
  tags text[] not null default '{}',
  publication_url text not null,
  citation_count integer not null default 0 check (citation_count >= 0),
  status text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  is_selected boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists publications_owner_id_idx
  on public.publications(owner_id);
create index if not exists publications_status_date_idx
  on public.publications(status, publication_date desc);
create index if not exists publications_selected_date_idx
  on public.publications(is_selected, publication_date desc)
  where status = 'published';

grant select on public.publications to anon;
grant select, insert, update, delete on public.publications to authenticated;
grant all on public.publications to service_role;

alter table public.publications enable row level security;

create policy "Published publications are publicly readable"
on public.publications for select
using (status = 'published' or (select auth.uid()) = owner_id);

create policy "Authors can create their own publications"
on public.publications for insert to authenticated
with check ((select auth.uid()) = owner_id);

create policy "Authors can update their own publications"
on public.publications for update to authenticated
using ((select auth.uid()) = owner_id)
with check ((select auth.uid()) = owner_id);

create policy "Authors can delete their own publications"
on public.publications for delete to authenticated
using ((select auth.uid()) = owner_id);

drop trigger if exists publications_set_updated_at on public.publications;
create trigger publications_set_updated_at
  before update on public.publications
  for each row execute procedure public.set_updated_at();
