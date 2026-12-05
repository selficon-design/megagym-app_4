with it as (
  select t.gender g, t.sub_category sub, t.name, t.sort_order so, d.ord dn, i->>'groupLabel' grp, i->>'rep' rep
  from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(d,ord), jsonb_array_elements(d.d->'items') i
  where t.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and coalesce(i->>'type','')<>'cardio'),
day_mode as (select g, sub, name, dn, mode() within group (order by rep) filter (where grp not ilike 'ABDOM%') dayrep from it group by 1,2,3,4)
select it.g, left(it.sub,24) sub, it.name,
  count(*) filter (where it.rep = dm.dayrep) abs_same_as_day,
  count(*) filter (where it.rep <> dm.dayrep) abs_different,
  string_agg(distinct it.rep, ' | ') filter (where it.rep <> dm.dayrep) diff_reps
from it join day_mode dm using (g, sub, name, dn)
where it.grp ilike 'ABDOM%'
group by it.g, it.sub, it.name, it.so order by it.g, it.sub, it.so
