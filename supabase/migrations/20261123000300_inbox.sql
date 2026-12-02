-- Texts and pictures sent to the Basic Phone agent by known callers. service_role only.
-- Unknown numbers are never stored here. Images live in the private teamapp-inbox bucket.
create table teamapp.inbox_items (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references teamapp.churches on delete cascade,
  person_id uuid,
  message_sid text,
  item_type text not null check (item_type in ('text', 'media')),
  body text,
  storage_path text,
  content_type text,
  kind text,
  extracted_text text,
  summary text,
  vendor text,
  receipt_date date,
  amount numeric(12, 2),
  currency text,
  status text not null default 'awaiting_instruction'
    check (status in ('awaiting_instruction', 'kept', 'emailed', 'noted', 'answered', 'unreadable')),
  instruction text,
  handled_at timestamptz,
  created_at timestamptz not null default now(),
  foreign key (church_id, person_id) references teamapp.people (church_id, id) on delete set null (person_id)
);

create index inbox_items_pending_idx on teamapp.inbox_items (church_id, person_id, status, created_at desc);

alter table teamapp.inbox_items enable row level security;
revoke all on teamapp.inbox_items from authenticated, anon, public;
grant select, insert, update, delete on teamapp.inbox_items to service_role;

-- Private bucket. The Worker refuses media over 10 MB; the live bucket also has a 10 MB file_size_limit.
insert into storage.buckets (id, name, public)
values ('teamapp-inbox', 'teamapp-inbox', false)
on conflict (id) do nothing;
