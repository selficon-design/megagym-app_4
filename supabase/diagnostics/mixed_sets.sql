with it as (
  select t.top_category top, t.gender g, t.sub_category sub, t.name, t.sort_order so, d.ord dn, i.ord io, i.i->>'set' st, left(btrim(i.i->>'exercise'),26) ex, (i.i->>'groupLabel' ilike 'ABDOM%') ab
  from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
  where coalesce(i.i->>'type','')<>'cardio'),
dm as (select top,g,sub,name,dn, mode() within group (order by st) mst, count(distinct st) nd from it group by 1,2,3,4,5)
select left(it.top,6) top, it.name, it.dn, dm.mst day_sets, it.ex, it.ab, it.st odd, count(*) cats
from it join dm using (top,g,sub,name,dn)
where dm.nd>1 and it.st<>dm.mst
group by 1,2,3,4,5,6,7, it.so order by 1, it.so, 3
