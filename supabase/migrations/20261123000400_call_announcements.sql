-- What the call line says after "Hey <name>": a short upcoming-schedule note, one per church.
-- body is the leader's text from the dashboard. When body is empty, the Worker builds the note
-- from Concierge Bot's public FAQ entry named in conciergebot_faq_slug (read only, never written here).
create table teamapp.call_announcements (
  church_id uuid primary key references teamapp.churches on delete cascade,
  body text check (body is null or char_length(body) <= 600),
  conciergebot_faq_slug text,
  updated_at timestamptz not null default now(),
  updated_by text
);

alter table teamapp.call_announcements enable row level security;

create policy call_announcements_leader on teamapp.call_announcements for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());

grant select, insert, update on teamapp.call_announcements to authenticated, service_role;
revoke all on teamapp.call_announcements from anon;
