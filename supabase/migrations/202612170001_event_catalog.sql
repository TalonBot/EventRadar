begin;

create table public.event_sources (
  id bigint generated always as identity primary key,
  slug text not null unique check (btrim(slug) <> ''),
  label text not null check (btrim(label) <> '')
);

create table public.event_categories (
  id bigint generated always as identity primary key,
  label text not null unique check (btrim(label) <> '')
);

create table public.event_venues (
  id bigint generated always as identity primary key,
  source_id bigint not null references public.event_sources,
  name text not null check (btrim(name) <> ''),
  address text,
  city text,
  country text check (country ~ '^[A-Z]{2}$'),
  latitude double precision,
  longitude double precision,
  coordinate_source text,
  unique (id, source_id),
  unique nulls not distinct (source_id, name, address, city, country),
  check (
    (latitude is null and longitude is null and coordinate_source is null)
    or (latitude is not null and longitude is not null and coordinate_source is not null
        and btrim(coordinate_source) <> ''
        and latitude between -90 and 90 and longitude between -180 and 180)
  )
);

create table public.events (
  id bigint generated always as identity primary key,
  source_id bigint not null references public.event_sources,
  external_id text not null check (btrim(external_id) <> ''),
  title text not null check (btrim(title) <> ''),
  starts_at timestamptz not null,
  ends_at timestamptz check (ends_at >= starts_at),
  source_url text not null check (source_url ~ '^https://[^/]+'),
  venue_id bigint,
  category_id bigint references public.event_categories,
  published_at timestamptz,
  updated_at timestamptz not null default now(),
  unique (source_id, external_id),
  foreign key (venue_id, source_id) references public.event_venues (id, source_id)
);

create index events_start_idx on public.events (starts_at, id) where published_at is not null;
create index events_venue_idx on public.events (venue_id, starts_at);
create index events_category_idx on public.events (category_id, starts_at);
create index event_venues_city_idx on public.event_venues (lower(city));
create index event_venues_coordinates_idx on public.event_venues (latitude, longitude)
  where latitude is not null;

alter table public.event_sources enable row level security;
alter table public.event_categories enable row level security;
alter table public.event_venues enable row level security;
alter table public.events enable row level security;

create policy events_read_published on public.events for select to anon, authenticated
  using (published_at <= now() and exists (
    select 1 from public.event_sources s where s.id = events.source_id and s.slug <> 'synthetic'
  ));
create policy event_sources_read on public.event_sources for select to anon, authenticated
  using (slug <> 'synthetic');
create policy event_categories_read on public.event_categories for select to anon, authenticated
  using (exists (select 1 from public.events e where e.category_id = event_categories.id));
create policy event_venues_read on public.event_venues for select to anon, authenticated
  using (exists (select 1 from public.events e where e.venue_id = event_venues.id));

revoke all on public.event_sources, public.event_categories, public.event_venues, public.events
  from public, anon, authenticated;
grant select on public.event_sources, public.event_categories, public.event_venues, public.events
  to anon, authenticated;
grant select, insert, update on public.event_sources, public.event_categories, public.event_venues, public.events
  to service_role;
grant usage on sequence public.event_sources_id_seq, public.event_categories_id_seq,
  public.event_venues_id_seq, public.events_id_seq to service_role;

create view public.published_events with (security_invoker = true) as
select e.id, e.title, e.starts_at, e.ends_at, e.source_url,
       v.name as venue, v.address, v.city, v.country, v.latitude, v.longitude,
       c.label as category
from public.events e
join public.event_sources s on s.id = e.source_id
left join public.event_venues v on v.id = e.venue_id and v.source_id = e.source_id
left join public.event_categories c on c.id = e.category_id
where e.published_at <= now() and s.slug <> 'synthetic';

revoke all on public.published_events from public, anon, authenticated;
grant select on public.published_events to anon, authenticated, service_role;

create function public.import_local_events(records jsonb) returns integer
language plpgsql security invoker set search_path = ''
as $$
declare
  row_data record;
  source_key bigint;
  venue_key bigint;
  category_key bigint;
  imported integer := 0;
begin
  if jsonb_typeof(records) is distinct from 'array' then
    raise exception 'expected an array';
  end if;
  insert into public.event_sources (slug, label)
  values ('synthetic', 'Lokalni testni dogodki')
  on conflict (slug) do update set label = excluded.label
  returning id into source_key;
  for row_data in select * from jsonb_to_recordset(records) as data(
    source text, external_id text, title text, starts_at timestamptz, source_url text,
    venue text, address text, city text, country text, category text,
    latitude double precision, longitude double precision, coordinate_source text
  ) loop
    if row_data.source is distinct from 'synthetic' then
      raise exception 'only synthetic events are accepted';
    end if;
    venue_key := null;
    category_key := null;
    if row_data.venue is not null then
      insert into public.event_venues as venue (
        source_id, name, address, city, country, latitude, longitude, coordinate_source
      ) values (
        source_key, row_data.venue, row_data.address, row_data.city, row_data.country,
        row_data.latitude, row_data.longitude, row_data.coordinate_source
      ) on conflict (source_id, name, address, city, country) do update
      set latitude = coalesce(excluded.latitude, venue.latitude),
          longitude = coalesce(excluded.longitude, venue.longitude),
          coordinate_source = coalesce(excluded.coordinate_source, venue.coordinate_source)
      returning id into venue_key;
    end if;
    if row_data.category is not null then
      insert into public.event_categories (label) values (row_data.category)
      on conflict (label) do update set label = excluded.label
      returning id into category_key;
    end if;
    insert into public.events (source_id, external_id, title, starts_at, source_url, venue_id, category_id)
    values (source_key, row_data.external_id, row_data.title, row_data.starts_at,
            row_data.source_url, venue_key, category_key)
    on conflict (source_id, external_id) do update
    set title = excluded.title, starts_at = excluded.starts_at, source_url = excluded.source_url,
        venue_id = excluded.venue_id, category_id = excluded.category_id,
        published_at = null, updated_at = now();
    imported := imported + 1;
  end loop;
  return imported;
end;
$$;

revoke all on function public.import_local_events(jsonb) from public, anon, authenticated;
grant execute on function public.import_local_events(jsonb) to service_role;

commit;
