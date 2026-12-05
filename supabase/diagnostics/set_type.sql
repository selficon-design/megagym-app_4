select jsonb_typeof(i->'set') ty, count(*) from public.template_programs t, jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i
where coalesce(i->>'type','')<>'cardio' group by 1
