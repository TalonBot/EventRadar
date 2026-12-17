begin;

insert into public.event_sources (slug, label)
values ('verification', 'Verification source');
insert into public.event_categories (label) values ('Verification category');
insert into public.event_venues (source_id, name, city, country)
select id, 'Verification venue', 'Maribor', 'SI'
from public.event_sources where slug = 'verification';
insert into public.events (source_id, external_id, title, starts_at, source_url, published_at, venue_id, category_id)
select s.id, cases.external_id, cases.external_id, now() + interval '1 day',
       'https://example.invalid/event', cases.published_at, v.id, c.id
from public.event_sources s
join public.event_venues v on v.source_id = s.id
cross join public.event_categories c
cross join (values ('visible', now()), ('draft', null), ('embargoed', now() + interval '1 day')) cases(external_id, published_at)
where s.slug = 'verification' and c.label = 'Verification category';

set local role service_role;
select public.import_local_events('[
  {"source":"synthetic","external_id":"1","title":"Before","starts_at":"2030-01-01T18:00:00+01:00",
   "source_url":"https://example.invalid/1","venue":"Fixture venue","city":"Maribor",
   "latitude":46.557,"longitude":15.646,"coordinate_source":"Synthetic fixture"}
]'::jsonb);
select public.import_local_events('[
  {"source":"synthetic","external_id":"1","title":"After","starts_at":"2030-01-02T18:00:00+01:00",
   "source_url":"https://example.invalid/1","venue":"Fixture venue","city":"Maribor"}
]'::jsonb);
do $$
begin
  if (select count(*) from public.events e join public.event_sources s on s.id=e.source_id
      where s.slug='synthetic') <> 1
     or not exists (select 1 from public.events e join public.event_venues v on v.id=e.venue_id
         where e.title='After' and e.published_at is null and v.latitude=46.557)
  then raise exception 'idempotent upsert or retained coordinates failed'; end if;
  begin
    perform public.import_local_events('[{"source":"mariborinfo"}]'::jsonb);
    raise exception 'production source accepted by synthetic RPC';
  exception when raise_exception then
    if sqlerrm <> 'only synthetic events are accepted' then raise; end if;
  end;
end;
$$;
reset role;

set local role anon;
do $$
begin
  if (select count(*) from public.events) <> 1
     or (select count(*) from public.published_events where title='visible'
         and venue='Verification venue' and category='Verification category') <> 1
  then raise exception 'anonymous published rows incorrect'; end if;
  if has_table_privilege('public.events', 'INSERT')
     or has_function_privilege('public.import_local_events(jsonb)', 'EXECUTE')
  then raise exception 'anonymous role has write access'; end if;
end;
$$;
reset role;

set local role authenticated;
do $$
begin
  if (select count(*) from public.published_events) <> 1
     or has_table_privilege('public.events', 'UPDATE')
     or has_function_privilege('public.import_local_events(jsonb)', 'EXECUTE')
  then raise exception 'authenticated catalog grants incorrect'; end if;
end;
$$;
reset role;

rollback;
