-- The leader's Podcast Planning page: per week, his greeting, the dates and prayer requests, and his
-- farewell; and each shipped day's episode. Prayer requests are member data: service role only, and
-- they go nowhere but the team's private episode.

create table teamapp.podcast_weeks (
  church_id uuid not null references teamapp.churches on delete cascade,
  week_start date not null check (extract(isodow from week_start) = 1),
  greeting text not null default '' check (char_length(greeting) <= 4000),
  notes text not null default '' check (char_length(notes) <= 4000),
  farewell text not null default '' check (char_length(farewell) <= 4000),
  updated_at timestamptz not null default now(),
  updated_by uuid,
  primary key (church_id, week_start)
);

create table teamapp.podcast_ships (
  church_id uuid not null references teamapp.churches on delete cascade,
  week_start date not null check (extract(isodow from week_start) = 1),
  day text not null check (day in ('mon', 'wed', 'fri')),
  audio_id text not null,
  v text not null,
  title text not null check (char_length(title) <= 300),
  seconds integer not null check (seconds > 0),
  size integer not null check (size > 0),
  chunks integer not null check (chunks > 0),
  shipped_at timestamptz not null default now(),
  shipped_by uuid,
  primary key (church_id, week_start, day),
  unique (church_id, audio_id)
);


alter table teamapp.podcast_weeks enable row level security;
alter table teamapp.podcast_ships enable row level security;
revoke all on teamapp.podcast_weeks, teamapp.podcast_ships from anon, authenticated;
grant select, insert, update, delete on teamapp.podcast_weeks, teamapp.podcast_ships to service_role;
