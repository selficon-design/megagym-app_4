select t.gender, right(t.sub_category,30) sub, t.name, jsonb_typeof(i->'failure') ft, i->>'failure' f, i->>'rep' rep, i->>'rest' rest, i->>'type' ty, i->>'failureSets' fs, count(*)
from public.template_programs t, jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i
where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and t.name like 'ACTIVE %'
group by 1,2,3,4,5,6,7,8,9 order by 1,2,3
