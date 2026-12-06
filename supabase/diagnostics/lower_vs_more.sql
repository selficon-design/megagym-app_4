with it as (
  select t.sub_category sub, t.name, d.ord dn, i.ord io, i.i
  from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') with ordinality i(i,ord)
  where t.gender='ΓΥΝΑΙΚΕΣ' and t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and coalesce(i.i->>'type','')<>'cardio')
select case when a.sub like '%ΚΑΙ ΑΕΡΟΒΙΟ%' then 'ΒΑΡΗ+ΑΕΡΟΒΙΟ' else 'ΒΑΡΗ' end kind, a.name, count(*) n,
  count(*) filter (where a.i->>'set' is distinct from b.i->>'set') d_set,
  count(*) filter (where a.i->>'rep' is distinct from b.i->>'rep') d_rep,
  count(*) filter (where a.i->>'failure' is distinct from b.i->>'failure') d_fail,
  count(*) filter (where a.i->>'rest' is distinct from b.i->>'rest') d_rest
from it a join it b on b.sub = replace(a.sub,'ΜΕ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ','ΜΕ ΑΚΟΜΗ ΠΕΡΙΣΣΟΤΕΡΗ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ') and a.name=b.name and a.dn=b.dn and a.io=b.io
where a.sub like '%· ΜΕ ΕΜΦΑΣΗ ΣΤΟ ΚΑΤΩ%'
group by 1, a.name order by 1, a.name
