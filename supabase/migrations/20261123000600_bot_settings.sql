-- Per-church settings for the dashboard's Bots pages. bot 'aa' is the phone and text line
-- (read by the call worker), bot 'web' is the website chat permissions plan (not enforced).
-- Service role only: the dashboard and call workers read and write it for the signed-in church.
create table teamapp.bot_settings (
  church_id uuid not null references teamapp.churches on delete cascade,
  bot text not null check (bot in ('aa', 'web')),
  settings jsonb not null default '{}'::jsonb check (jsonb_typeof(settings) = 'object' and pg_column_size(settings) < 200000),
  updated_at timestamptz not null default now(),
  updated_by text,
  primary key (church_id, bot)
);

alter table teamapp.bot_settings enable row level security;

revoke all on teamapp.bot_settings from anon, authenticated;
grant select, insert, update, delete on teamapp.bot_settings to service_role;
