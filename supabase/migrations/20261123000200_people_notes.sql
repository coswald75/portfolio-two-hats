-- Church CRM import (Notion) for the Basic Phone agent. Real rows are loaded out of band, never in this repo.
alter table teamapp.people add column relationship_note text;

alter table teamapp.people drop constraint people_source_check;
alter table teamapp.people add constraint people_source_check
  check (source = any (array['manual', 'pco', 'csv', 'sheet', 'notion']));
