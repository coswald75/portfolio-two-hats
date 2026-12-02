-- Basic Phone agent. Phone numbers are inserted out of band, never in this file.
-- pin_hash, when set, is pbkdf2-sha256$iterations$salt$hash (see call/src/agent/pin.ts).

create table teamapp.households (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references teamapp.churches on delete cascade,
  name text not null,
  anniversary date,
  kids text,
  notes text,
  created_at timestamptz not null default now(),
  unique (church_id, id)
);

alter table teamapp.people
  add column household_id uuid,
  add column birthday date,
  add column last_contact date,
  add column next_follow_up date,
  add column prayer_need text;

alter table teamapp.people
  add constraint people_household_fk
  foreign key (church_id, household_id)
  references teamapp.households (church_id, id)
  on delete set null;

create index people_household_idx on teamapp.people (household_id);

-- Allowlist for the voice agent. service_role only: it holds phone numbers and PIN hashes.
create table teamapp.agent_callers (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references teamapp.churches on delete cascade,
  phone text not null,
  person_id uuid,
  email text,
  pin_hash text,
  created_at timestamptz not null default now(),
  unique (phone),
  foreign key (church_id, person_id) references teamapp.people (church_id, id) on delete cascade
);

alter table teamapp.households enable row level security;
alter table teamapp.agent_callers enable row level security;

create policy households_leader on teamapp.households for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());

grant select, insert, update, delete on teamapp.households to authenticated, service_role;

revoke all on teamapp.agent_callers from authenticated, anon, public;
grant select, insert, update, delete on teamapp.agent_callers to service_role;
