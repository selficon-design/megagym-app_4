select t.name, right(t.sub_category,22) sub, t.gender g,
  jsonb_array_length(t.data->'days') days,
  (select string_agg(distinct (i->>'set'), '/') from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where coalesce(i->>'type','')<>'cardio') sets,
  (select string_agg(distinct (i->>'rep'), '/') from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where coalesce(i->>'type','')<>'cardio' and i->>'groupLabel' not ilike 'ABDOM%') reps,
  (select string_agg(distinct (i->>'failure'), '/') from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where coalesce(i->>'type','')<>'cardio') fail,
  (select string_agg(distinct (i->>'rest'), '/') from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where coalesce(i->>'type','')<>'cardio') rest,
  (select string_agg(distinct (i->>'tempo'), '/') from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where coalesce(i->>'type','')<>'cardio') tempo,
  (select count(*) from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where coalesce(i->>'type','')<>'cardio') n_weights,
  (select count(*) from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where i->>'type'='cardio') n_cardio,
  (select string_agg(distinct coalesce(i->>'minutes','?')||'′', '/') from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where i->>'type'='cardio') cardio_min,
  (select count(distinct btrim(i->>'exercise')) from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where coalesce(i->>'type','')<>'cardio') n_ex
from public.template_programs t
where t.top_category='ΚΑΥΣΗΣ ΛΙΠΟΥΣ' and t.name like 'ACTIVE %'
order by g, sub, t.sort_order
