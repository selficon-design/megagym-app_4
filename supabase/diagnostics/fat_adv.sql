select t.name, d.ord dn, (i->>'groupLabel' ilike 'ABDOM%') abs, i->>'rep' rep, i->>'failure' f, i->>'rest' rest, count(*)
from public.template_programs t, jsonb_array_elements(t.data->'days') with ordinality d(dd,ord), jsonb_array_elements(d.dd->'items') i
where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and t.name like 'ADVANCED %' and coalesce(i->>'type','')<>'cardio'
group by 1,2,3,4,5,6 order by 1,2,3
