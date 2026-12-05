with it as (
  select t.top_category top, t.gender g, t.sub_category sub, t.name, d.ord dn, i->>'groupLabel' grp, btrim(i->>'exercise') ex, i->>'rep' rep
  from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') i
  where t.top_category='ΑΥΞΗΣΗ ΜΥΙΚΟΥ ΙΣΤΟΥ' and coalesce(i->>'type','')<>'cardio'),
dm as (select top,g,sub,name,dn, mode() within group (order by rep) filter (where grp not ilike 'ABDOM%') dayrep from it group by 1,2,3,4,5)
select case when it.ex ilike '%μηχάνημα%' then 'ΜΗΧΑΝΗΜΑ' when it.ex ilike '%πάγκο%' then 'ΠΑΓΚΟΣ' else it.ex end abs_kind,
  case when it.rep=dm.dayrep then 'ίδιες με τη μέρα' when it.rep='13 έως 15' then '13-15 (διαφορετικές)' else 'άλλο: '||it.rep end vs_day,
  count(*), string_agg(distinct it.name, ', ') progs
from it join dm using (top,g,sub,name,dn) where it.grp ilike 'ABDOM%'
group by 1,2 order by 1,2
