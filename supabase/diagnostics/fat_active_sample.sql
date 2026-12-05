select t.gender, right(t.sub_category,32) sub, t.name, i->>'rep' rep, i->>'failure' f, i->>'rest' rest, count(*)
from public.template_programs t, jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i
where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and t.name like 'ACTIVE %' and coalesce(i->>'type','')<>'cardio'
group by 1,2,3,4,5,6 order by 1,2,3
