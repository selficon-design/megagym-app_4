select t.name, (i->>'groupLabel' ilike 'ABDOM%') abs, i->>'rep' rep, i->>'set' st, i->>'failure' f, i->>'rest' rest, count(*)
from public.template_programs t, jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i
where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and t.name in ('PRO 1','PRO 2','PRO 3','PRO 4') and coalesce(i->>'type','')<>'cardio'
group by 1,2,3,4,5,6 order by 1,2,3
