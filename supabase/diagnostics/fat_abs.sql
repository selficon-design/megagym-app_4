select i->>'rep' rep, count(*) from public.template_programs t, jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i
where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and i->>'groupLabel' ilike 'ABDOMINALS%' group by 1
