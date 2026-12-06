select t.gender, t.name, t.num_days, t.sort_order, t.is_published, t.photo_url is not null ph,
 (select string_agg(d->>'label' || ':' || (select string_agg((i->>'equipment')||' '||(i->>'minutes')||''''||case when i->>'mode'='drill' then ' '||(i->>'drillCount')||'DR' else '' end, ' + ' order by o) from jsonb_array_elements(d->'items') with ordinality x(i,o)), ' | ')
  from jsonb_array_elements(t.data->'days') d) days
from public.template_programs t where t.sub_category='ΚΑΥΣΗ ΛΙΠΟΥΣ ΜΕ ΑΕΡΟΒΙΟ' order by 1,4;
