with it as (
  select t.top_category top, t.gender g, t.sub_category sub, t.name, t.sort_order so, d.ord dn, i.ord io, i.i->>'rep' rep, left(btrim(i.i->>'exercise'),26) ex
  from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
  where coalesce(i.i->>'type','')<>'cardio' and coalesce(i.i->>'groupLabel','') not ilike 'ABDOMINALS%'),
dm as (select top,g,sub,name,dn, mode() within group (order by rep) mrep, count(distinct rep) nd, count(*) n from it group by 1,2,3,4,5)
select left(it.top,6) top, it.g, right(it.sub,30) sub, it.name, it.dn, dm.mrep day_reps, it.io, it.ex, it.rep odd_rep, dm.n
from it join dm using (top,g,sub,name,dn)
where dm.nd>1 and it.rep<>dm.mrep
order by 1,2,3,it.so,it.dn,it.io
