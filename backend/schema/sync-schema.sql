-- All My Circles synchronized data contract for S04.
-- Postgres remains the system of record. Source assets stay in object storage and are referenced by key/URL only.

create extension if not exists pgcrypto;

create table if not exists app_users (
  id uuid primary key default gen_random_uuid(),
  email text not null unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists sync_runs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references app_users(id) on delete cascade,
  status text not null check (status in ('idle', 'syncing', 'healthy', 'needs_attention')),
  pending_count integer not null default 0,
  last_successful_sync_at timestamptz,
  last_failure_phase text,
  last_failure_code text,
  last_failure_summary text,
  observed_at timestamptz not null default now()
);

create table if not exists entitlement_snapshots (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references app_users(id) on delete cascade,
  tier text not null check (tier in ('free', 'paid')),
  source text not null check (source in ('backend_authenticated', 'backendAuthenticated')),
  contacts_used integer not null default 0 check (contacts_used >= 0),
  contact_limit integer check (contact_limit is null or contact_limit >= 0),
  feature_gates jsonb not null default '{"followUpReminders": false, "workspaceExport": false, "bulkOperations": false}'::jsonb,
  attention_state text not null default 'ok' check (attention_state in ('ok', 'needsAttention')),
  attention_code text,
  attention_summary text,
  stale_after_seconds integer not null default 900 check (stale_after_seconds > 0),
  last_refreshed_at timestamptz not null default now(),
  last_successful_refresh_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint entitlement_snapshot_attention_check check (
    (attention_state = 'ok' and attention_code is null)
    or attention_state = 'needsAttention'
  )
);
create index if not exists entitlement_snapshots_user_refresh_idx on entitlement_snapshots(user_id, last_refreshed_at desc);

create table if not exists circles (
  id uuid primary key,
  user_id uuid not null references app_users(id) on delete cascade,
  name text not null,
  emoji text not null default '',
  notes text not null default '',
  smart_rule_seed jsonb not null default '{}'::jsonb,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  remote_record_id text,
  sync_state text not null default 'pending_upload',
  last_attempted_at timestamptz,
  last_synced_at timestamptz,
  retry_count integer not null default 0,
  last_failure_phase text,
  last_failure_code text,
  last_failure_summary text
);
create index if not exists circles_user_updated_idx on circles(user_id, updated_at desc);

create table if not exists events (
  id uuid primary key,
  user_id uuid not null references app_users(id) on delete cascade,
  name text not null,
  venue_name text not null default '',
  notes text not null default '',
  created_at timestamptz not null,
  updated_at timestamptz not null,
  remote_record_id text,
  sync_state text not null default 'pending_upload',
  last_attempted_at timestamptz,
  last_synced_at timestamptz,
  retry_count integer not null default 0,
  last_failure_phase text,
  last_failure_code text,
  last_failure_summary text
);
create index if not exists events_user_updated_idx on events(user_id, updated_at desc);

create table if not exists contacts (
  id uuid primary key,
  user_id uuid not null references app_users(id) on delete cascade,
  full_name text not null,
  given_name text not null default '',
  family_name text not null default '',
  organization_name text not null default '',
  role_title text not null default '',
  email_address text not null default '',
  phone_number text not null default '',
  linkedin_url text not null default '',
  notes text not null default '',
  interest_tags jsonb not null default '[]'::jsonb,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  remote_record_id text,
  sync_state text not null default 'pending_upload',
  pending_asset_count integer not null default 0,
  last_attempted_at timestamptz,
  last_synced_at timestamptz,
  retry_count integer not null default 0,
  last_failure_phase text,
  last_failure_code text,
  last_failure_summary text
);
create index if not exists contacts_user_updated_idx on contacts(user_id, updated_at desc);
create index if not exists contacts_user_name_idx on contacts(user_id, lower(full_name));
create index if not exists contacts_user_org_idx on contacts(user_id, lower(organization_name));

create table if not exists contact_circle_memberships (
  contact_id uuid not null references contacts(id) on delete cascade,
  circle_id uuid not null references circles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (contact_id, circle_id)
);

create table if not exists encounters (
  id uuid primary key,
  user_id uuid not null references app_users(id) on delete cascade,
  contact_id uuid not null references contacts(id) on delete cascade,
  event_id uuid references events(id) on delete set null,
  occurred_at timestamptz,
  location_name text not null default '',
  event_name text not null default '',
  notes text not null default '',
  interest_tags jsonb not null default '[]'::jsonb,
  remote_record_id text,
  sync_state text not null default 'pending_upload',
  last_attempted_at timestamptz,
  last_synced_at timestamptz,
  retry_count integer not null default 0,
  last_failure_phase text,
  last_failure_code text,
  last_failure_summary text
);
create index if not exists encounters_contact_time_idx on encounters(contact_id, occurred_at desc nulls last);

create table if not exists source_captures (
  id uuid primary key,
  user_id uuid not null references app_users(id) on delete cascade,
  contact_id uuid not null references contacts(id) on delete cascade,
  capture_kind text not null,
  asset_reference text not null default '',
  original_filename text not null default '',
  mime_type text not null default '',
  extracted_text text not null default '',
  confidence_score double precision,
  remote_asset_id text,
  storage_bucket text,
  storage_object_key text,
  storage_public_url text,
  created_at timestamptz not null,
  remote_record_id text,
  sync_state text not null default 'pending_upload',
  last_attempted_at timestamptz,
  last_synced_at timestamptz,
  retry_count integer not null default 0,
  last_failure_phase text,
  last_failure_code text,
  last_failure_summary text,
  constraint source_capture_storage_ref_check check (
    remote_asset_id is null
    or storage_object_key is not null
    or storage_public_url is not null
  )
);
create index if not exists source_captures_contact_created_idx on source_captures(contact_id, created_at desc);

create view if not exists entitlement_snapshot_projection as
select
  user_id,
  tier,
  source,
  contacts_used,
  contact_limit,
  case
    when contact_limit is null then null
    else greatest(contact_limit - contacts_used, 0)
  end as contacts_remaining,
  feature_gates,
  case
    when extract(epoch from (now() - last_refreshed_at)) >= stale_after_seconds then 'needsAttention'
    else attention_state
  end as attention_state,
  case
    when extract(epoch from (now() - last_refreshed_at)) >= stale_after_seconds then 'entitlement.snapshot.stale'
    else attention_code
  end as attention_code,
  case
    when extract(epoch from (now() - last_refreshed_at)) >= stale_after_seconds then coalesce(attention_summary, 'The backend-authenticated entitlement snapshot is stale.')
    else attention_summary
  end as attention_summary,
  last_refreshed_at,
  last_successful_refresh_at,
  stale_after_seconds,
  (extract(epoch from (now() - last_refreshed_at)) >= stale_after_seconds) as is_stale
from entitlement_snapshots;

create view if not exists sync_attention_records as
select 'contact'::text as entity_type, id as record_id, user_id, last_failure_phase, last_failure_code, last_failure_summary, retry_count, last_attempted_at
from contacts
where last_failure_code is not null
union all
select 'encounter'::text, id, user_id, last_failure_phase, last_failure_code, last_failure_summary, retry_count, last_attempted_at
from encounters
where last_failure_code is not null
union all
select 'circle'::text, id, user_id, last_failure_phase, last_failure_code, last_failure_summary, retry_count, last_attempted_at
from circles
where last_failure_code is not null
union all
select 'event'::text, id, user_id, last_failure_phase, last_failure_code, last_failure_summary, retry_count, last_attempted_at
from events
where last_failure_code is not null
union all
select 'source_capture'::text, id, user_id, last_failure_phase, last_failure_code, last_failure_summary, retry_count, last_attempted_at
from source_captures
where last_failure_code is not null;

alter table if exists contacts
  add column if not exists circle_memberships jsonb not null default '[]'::jsonb;

alter table if exists contacts
  add column if not exists encounter_context jsonb not null default '[]'::jsonb;

alter table if exists contacts
  add column if not exists source_capture_references jsonb not null default '[]'::jsonb;

create or replace view workspace_contact_projection as
select
  c.user_id,
  c.id as contact_id,
  c.full_name as display_name,
  c.organization_name,
  c.role_title,
  c.notes,
  c.interest_tags,
  coalesce(c.circle_memberships, '[]'::jsonb) as circle_memberships,
  coalesce(c.encounter_context, '[]'::jsonb) as encounter_context,
  coalesce(c.source_capture_references, '[]'::jsonb) as source_capture_references,
  (
    select max(nullif(entry->>'occurred_at', '')::timestamptz)
    from jsonb_array_elements(coalesce(c.encounter_context, '[]'::jsonb)) entry
    where nullif(entry->>'occurred_at', '') is not null
  ) as last_encounter_at,
  (
    select coalesce(nullif(entry->>'event_name', ''), nullif(entry->>'linked_event_name', ''))
    from jsonb_array_elements(coalesce(c.encounter_context, '[]'::jsonb)) entry
    order by nullif(entry->>'occurred_at', '')::timestamptz desc nulls last, coalesce(entry->>'event_name', entry->>'linked_event_name') asc
    limit 1
  ) as last_event_name,
  (
    select nullif(entry->>'location_name', '')
    from jsonb_array_elements(coalesce(c.encounter_context, '[]'::jsonb)) entry
    order by nullif(entry->>'occurred_at', '')::timestamptz desc nulls last, entry->>'location_name' asc
    limit 1
  ) as last_location_name,
  trim(both ' ' from concat_ws(
    ' ',
    c.full_name,
    c.organization_name,
    c.role_title,
    c.notes,
    (
      select string_agg(coalesce(nullif(entry->>'circle_name', ''), ''), ' ')
      from jsonb_array_elements(coalesce(c.circle_memberships, '[]'::jsonb)) entry
    ),
    (
      select string_agg(coalesce(nullif(entry->>'event_name', ''), nullif(entry->>'linked_event_name', ''), ''), ' ')
      from jsonb_array_elements(coalesce(c.encounter_context, '[]'::jsonb)) entry
    ),
    (
      select string_agg(coalesce(nullif(entry->>'location_name', ''), ''), ' ')
      from jsonb_array_elements(coalesce(c.encounter_context, '[]'::jsonb)) entry
    ),
    (
      select string_agg(coalesce(nullif(entry->>'original_filename', ''), ''), ' ')
      from jsonb_array_elements(coalesce(c.source_capture_references, '[]'::jsonb)) entry
    )
  )) as workspace_search_document,
  c.remote_record_id,
  c.sync_state,
  c.pending_asset_count,
  c.last_attempted_at,
  c.last_synced_at,
  c.retry_count,
  c.last_failure_phase,
  c.last_failure_code,
  c.last_failure_summary,
  c.created_at,
  c.updated_at
from contacts c;

create or replace view workspace_contact_timeline_projection as
select
  c.user_id,
  c.id as contact_id,
  nullif(entry->>'encounter_id', '')::uuid as encounter_id,
  nullif(entry->>'event_id', '')::uuid as event_id,
  coalesce(nullif(entry->>'event_name', ''), nullif(entry->>'linked_event_name', ''), '') as event_name,
  nullif(entry->>'linked_event_name', '') as linked_event_name,
  coalesce(entry->>'location_name', '') as location_name,
  coalesce(entry->>'notes', '') as notes,
  nullif(entry->>'occurred_at', '')::timestamptz as occurred_at,
  coalesce(entry->'interest_tags', '[]'::jsonb) as interest_tags,
  coalesce(c.source_capture_references, '[]'::jsonb) as source_capture_references
from contacts c
cross join lateral jsonb_array_elements(coalesce(c.encounter_context, '[]'::jsonb)) entry;
