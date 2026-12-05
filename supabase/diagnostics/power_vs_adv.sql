with it as (
  select t.gender g, t.sub_category sub, t.name, d.ord dn, i.ord io, i.i
  from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
  where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and t.name in ('POWER 1','POWER 2','POWER 3','ADVANCED 1','ADVANCED 2','ADVANCED 3'))
select a.g, right(a.sub,22) sub, a.name||' vs '||b.name cmp,
  count(*) total,
  count(*) filter (where a.i->>'exercise' is distinct from b.i->>'exercise') diff_ex,
  count(*) filter (where a.i->>'set' is distinct from b.i->>'set') diff_set,
  string_agg(distinct (a.i->>'set')||'/'||(b.i->>'set'),' ') sets,
  count(*) filter (where a.i->>'rep' is distinct from b.i->>'rep') diff_rep,
  count(*) filter (where a.i->>'rest' is distinct from b.i->>'rest') diff_rest,
  count(*) filter (where a.i->>'failure' is distinct from b.i->>'failure') diff_fail,
  string_agg(distinct (a.i->>'failure')||'/'||(b.i->>'failure'),' ') fails,
  count(*) filter (where a.i->>'tempo' is distinct from b.i->>'tempo') diff_tempo,
  (select count(*) from jsonb_array_elements((select data->'days' from public.template_programs x where x.gender=a.g and x.sub_category=a.sub and x.name=a.name))) days_a,
  (select count(*) from jsonb_array_elements((select data->'days' from public.template_programs x where x.gender=a.g and x.sub_category=a.sub and x.name=b.name))) days_b
from it a join it b on a.g=b.g and a.sub=b.sub and a.dn=b.dn and a.io=b.io
 and ((a.name='POWER 1' and b.name='ADVANCED 1') or (a.name='POWER 2' and b.name='ADVANCED 2') or (a.name='POWER 3' and b.name='ADVANCED 3'))
group by a.g, a.sub, a.name, b.name order by 1,2,3
