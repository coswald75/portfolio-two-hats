-- Contact details from the church CRM for the agent (known callers in their own church only).
-- Real values are loaded out of band, never in this repo.
alter table teamapp.households
  add column address text,
  add column phone text,
  add column email text,
  add column next_follow_up date;

alter table teamapp.people add column address text;
