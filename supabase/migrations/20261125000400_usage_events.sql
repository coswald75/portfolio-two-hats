-- Usage events for the leader's Activity page, and anonymous podcast feed fetch counts.
-- Counts and timestamps only. No message bodies, transcripts, scores, or report content.
-- service_role only, like study_marks: the web and call Workers write, and only a leader reads
-- through the Worker. Members never see this table.

create table teamapp.usage_events (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references teamapp.churches on delete cascade,
  person_id uuid not null,
  tool text not null check (tool ~ '^[A-Za-z][A-Za-z0-9 ]{0,39}$'),
  -- Optional kind or audio id. Never a body, score, or transcript.
  detail text check (detail is null or char_length(detail) between 1 and 80),
  at timestamptz not null default now(),
  unique (church_id, id),
  foreign key (church_id, person_id) references teamapp.people (church_id, id) on delete cascade
);
create index usage_events_by_man on teamapp.usage_events (church_id, person_id, at desc);
create index usage_events_by_tool on teamapp.usage_events (church_id, person_id, tool, at desc);

-- One row per fetch of the private team feed or an episode file. No IP, user agent, or person_id:
-- a podcast app fetch cannot identify which man listened.
create table teamapp.feed_hits (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references teamapp.churches on delete cascade,
  -- Audio or item id when the request was for a single file; null for the feed itself.
  item_key text check (item_key is null or char_length(item_key) between 1 and 80),
  at timestamptz not null default now()
);
create index feed_hits_by_church on teamapp.feed_hits (church_id, at desc);
create index feed_hits_by_item on teamapp.feed_hits (church_id, item_key, at desc);

alter table teamapp.usage_events enable row level security;
alter table teamapp.feed_hits enable row level security;

revoke all on teamapp.usage_events, teamapp.feed_hits from anon, authenticated, public;
grant select, insert, update, delete on teamapp.usage_events, teamapp.feed_hits to service_role;
