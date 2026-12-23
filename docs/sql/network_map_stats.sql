-- Totals for the homepage map and running count on myyoganetwork.org.
-- Additive: one read-only function. Table policies on teacher_pages do not change.
-- Returns counts by state/region and country only: no names, cities, links or ids.
-- Undo: drop function public.network_map_stats();

create or replace function public.network_map_stats()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'total', (select count(*) from public.teacher_pages),
    'places', (
      select coalesce(
        jsonb_agg(jsonb_build_object('country', country, 'region', region, 'n', n)
                  order by n desc, country, region), '[]'::jsonb)
      from (
        select country, region, count(*) as n
        from public.teacher_pages
        where country is not null
        group by country, region
      ) p
    )
  );
$$;

revoke all on function public.network_map_stats() from public;
grant execute on function public.network_map_stats() to anon, authenticated;
