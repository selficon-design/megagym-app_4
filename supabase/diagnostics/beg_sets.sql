select t.name, left(t.top_category,6) top, i->>'set' st, count(*) from public.template_programs t, jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i
where t.name like 'BEGINNER%' and coalesce(i->>'type','')<>'cardio' group by 1,2,3 order by 1,2,3
