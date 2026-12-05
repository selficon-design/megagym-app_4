select t.gender, right(t.sub_category,40) sub, t.name, t.is_published vis, jsonb_array_length(t.data->'days') days,
  (select string_agg(distinct (i->>'minutes')||'′ '||(i->>'equipment'),',') from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where i->>'type'='cardio') cardio,
  (select count(*) from jsonb_array_elements(t.data->'days') d, jsonb_array_elements(d->'items') i where i->>'type'='cardio') n_cardio,
  (select x.name from public.template_programs x where x.id::text=t.data->>'next') nxt
from public.template_programs t where t.sub_category like 'ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΒΑΡΗ ΚΑΙ ΑΕΡΟΒΙΟ%' order by 1,2,t.sort_order
