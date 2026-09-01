create table if not exists public.contact_inquiries (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 120),
  organization text not null check (char_length(organization) between 1 and 160),
  email text not null check (char_length(email) between 3 and 320),
  message text not null default '' check (char_length(message) <= 5000),
  status text not null default 'new' check (status in ('new', 'contacted', 'closed')),
  source text not null default 'website_contact',
  slack_notified_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists contact_inquiries_created_at_idx
  on public.contact_inquiries(created_at desc);

alter table public.contact_inquiries enable row level security;

revoke all on public.contact_inquiries from anon, authenticated;
grant all on public.contact_inquiries to service_role;

