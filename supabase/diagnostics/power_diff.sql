with it as (
  select t.gender g, t.sub_category sub, t.name, d.ord dn, i.ord io, i.i
  from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
  where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and t.name in ('POWER 1','POWER 2','POWER 3'))
select right(a.sub,30) sub, a.g, b.name vs,
  count(*) filter (where a.i->>'exercise' is distinct from b.i->>'exercise') diff_ex,
  count(*) filter (where a.i->'equipment' is distinct from b.i->'equipment') diff_eq,
  count(*) filter (where a.i->>'set' is distinct from b.i->>'set') diff_set,
  string_agg(distinct (a.i->>'set')||'→'||(b.i->>'set'), ' ') filter (where a.i->>'set' is distinct from b.i->>'set') sets,
  count(*) filter (where a.i->>'rep' is distinct from b.i->>'rep') diff_rep,
  count(*) filter (where a.i->>'rest' is distinct from b.i->>'rest') diff_rest,
  count(*) filter (where a.i->>'tempo' is distinct from b.i->>'tempo') diff_tempo,
  count(*) filter (where a.i->>'failure' is distinct from b.i->>'failure') diff_fail,
  count(*) filter (where a.i->>'failureSets' is distinct from b.i->>'failureSets') diff_fsets,
  count(*) filter (where a.i->>'minutes' is distinct from b.i->>'minutes') diff_min,
  count(*) total
from it a join it b on a.g=b.g and a.sub=b.sub and a.dn=b.dn and a.io=b.io and a.name='POWER 1' and b.name in ('POWER 2','POWER 3')
group by 1,2,3 order by 2,1,3
