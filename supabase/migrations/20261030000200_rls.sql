-- RLS (MCP-App-Spec §4). Leaders get CRUD inside their church; members see only what is theirs.
-- The helpers are security definer so policies can read memberships and targets without recursing.

create function teamapp.my_church() returns uuid
  language sql stable security definer set search_path = ''
  as $$ select church_id from teamapp.memberships where user_id = auth.uid() $$;

create function teamapp.my_person() returns uuid
  language sql stable security definer set search_path = ''
  as $$ select person_id from teamapp.memberships where user_id = auth.uid() $$;

create function teamapp.is_leader() returns boolean
  language sql stable security definer set search_path = ''
  as $$ select exists (select 1 from teamapp.memberships where user_id = auth.uid() and role = 'leader') $$;

-- True when the caller is in the item's audience and the item is published.
create function teamapp.can_see_item(target_item uuid) returns boolean
  language sql stable security definer set search_path = ''
  as $$
    select exists (
      select 1
        from teamapp.items i
        join teamapp.v_item_people v on v.item_id = i.id
        join teamapp.memberships m on m.person_id = v.person_id and m.church_id = i.church_id
       where i.id = target_item and i.status = 'published' and m.user_id = auth.uid()
    )
  $$;

-- True for a leader of the church that owns the row a child table points at.
create function teamapp.leads_item(target_item uuid) returns boolean
  language sql stable security definer set search_path = ''
  as $$
    select teamapp.is_leader() and exists (
      select 1 from teamapp.items where id = target_item and church_id = teamapp.my_church()
    )
  $$;

create function teamapp.leads_team(target_team uuid) returns boolean
  language sql stable security definer set search_path = ''
  as $$
    select teamapp.is_leader() and exists (
      select 1 from teamapp.teams where id = target_team and church_id = teamapp.my_church()
    )
  $$;

create function teamapp.leads_person(target_person uuid) returns boolean
  language sql stable security definer set search_path = ''
  as $$
    select teamapp.is_leader() and exists (
      select 1 from teamapp.people where id = target_person and church_id = teamapp.my_church()
    )
  $$;

revoke execute on all functions in schema teamapp from public, anon;
grant execute on all functions in schema teamapp to authenticated, service_role;

-- Name and photo of the caller's leaders only. Runs with the owner's rights on purpose: members
-- can't read other people rows directly, and this view exposes no phone or email.
create view teamapp.v_directory as
  select p.id, p.church_id, p.first_name, p.last_name, p.photo_url
    from teamapp.people p
    join teamapp.memberships m on m.person_id = p.id and m.church_id = p.church_id
   where m.role = 'leader' and p.church_id = teamapp.my_church();

alter table teamapp.churches enable row level security;
alter table teamapp.people enable row level security;
alter table teamapp.teams enable row level security;
alter table teamapp.team_members enable row level security;
alter table teamapp.memberships enable row level security;
alter table teamapp.episodes enable row level security;
alter table teamapp.items enable row level security;
alter table teamapp.item_targets enable row level security;
alter table teamapp.item_events enable row level security;
alter table teamapp.call_logs enable row level security;
alter table teamapp.pastoral_notes enable row level security;
alter table teamapp.imports enable row level security;
alter table teamapp.audit_log enable row level security;

revoke all on all tables in schema teamapp from anon, public;
grant select, insert, update, delete on all tables in schema teamapp to authenticated, service_role;
grant usage on all sequences in schema teamapp to service_role;

-- churches
create policy churches_read on teamapp.churches for select to authenticated
  using (id = teamapp.my_church());
create policy churches_leader_update on teamapp.churches for update to authenticated
  using (id = teamapp.my_church() and teamapp.is_leader())
  with check (id = teamapp.my_church());

-- people
create policy people_leader on teamapp.people for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());
create policy people_self on teamapp.people for select to authenticated
  using (id = teamapp.my_person());

-- teams and team_members: leaders only
create policy teams_leader on teamapp.teams for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());
create policy team_members_leader on teamapp.team_members for all to authenticated
  using (teamapp.leads_team(team_id))
  with check (teamapp.leads_team(team_id) and teamapp.leads_person(person_id));

-- memberships
create policy memberships_leader on teamapp.memberships for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());
create policy memberships_self on teamapp.memberships for select to authenticated
  using (user_id = auth.uid());

-- episodes: leaders only (members get audio through signed URLs)
create policy episodes_leader on teamapp.episodes for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());

-- items: members never see drafts
create policy items_leader on teamapp.items for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());
create policy items_member on teamapp.items for select to authenticated
  using (church_id = teamapp.my_church() and teamapp.can_see_item(id));

-- item_targets: leaders only
create policy item_targets_leader on teamapp.item_targets for all to authenticated
  using (teamapp.leads_item(item_id))
  with check (
    teamapp.leads_item(item_id)
    and (person_id is null or teamapp.leads_person(person_id))
    and (team_id is null or teamapp.leads_team(team_id))
  );

-- item_events: a man reads and writes only his own rows, on items he can see
create policy item_events_leader on teamapp.item_events for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());
create policy item_events_own_read on teamapp.item_events for select to authenticated
  using (person_id = teamapp.my_person());
create policy item_events_own_insert on teamapp.item_events for insert to authenticated
  with check (
    person_id = teamapp.my_person()
    and church_id = teamapp.my_church()
    and teamapp.can_see_item(item_id)
  );

-- call_logs: Final-Build-Plan §6: a man's log reaches leaders only after he approves and shares it
create policy call_logs_own on teamapp.call_logs for all to authenticated
  using (person_id = teamapp.my_person())
  with check (person_id = teamapp.my_person() and church_id = teamapp.my_church());
create policy call_logs_leader_read on teamapp.call_logs for select to authenticated
  using (
    church_id = teamapp.my_church() and teamapp.is_leader()
    and status = 'approved' and shared_with_leaders
  );

-- pastoral_notes: leaders only; 'author' notes stay with their author
create policy pastoral_notes_leader on teamapp.pastoral_notes for all to authenticated
  using (
    church_id = teamapp.my_church() and teamapp.is_leader()
    and (visibility = 'leaders' or author_id = teamapp.my_person())
  )
  with check (
    church_id = teamapp.my_church() and teamapp.is_leader()
    and author_id = teamapp.my_person()
  );

-- imports: leaders only
create policy imports_leader on teamapp.imports for all to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader())
  with check (church_id = teamapp.my_church() and teamapp.is_leader());

-- audit_log: leaders read; only the service role writes, so the trail can't be edited
create policy audit_log_leader_read on teamapp.audit_log for select to authenticated
  using (church_id = teamapp.my_church() and teamapp.is_leader());
revoke insert, update, delete on teamapp.audit_log from authenticated;
